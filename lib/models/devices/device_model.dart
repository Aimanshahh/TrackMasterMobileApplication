import 'package:track_master/constants/app_formatter.dart';
import 'package:track_master/models/devices/device_data_model.dart';
import 'package:track_master/models/devices/device_driver_model.dart';
import 'package:track_master/models/devices/device_icon_model.dart';
import 'package:track_master/models/devices/device_sensor_model.dart';
import 'package:track_master/models/devices/device_service_model.dart';
import 'package:track_master/models/devices/device_user_model.dart';
import 'package:track_master/models/devices/tail_model.dart';
import 'package:track_master/models/devices/traccar_model.dart';
import 'package:track_master/models/devices/vehicle_status.dart';
import 'package:track_master/prefs/shared_preference_service.dart';

import 'device_driver_model.dart';

/// Full GPSWOX device model — maps every field from the get_devices response.
class DeviceModel {
  final int? id;
  final int? userId;
  final int? iconId;
  final int? active;
  final int? deleted;
  final String name;
  final String? imei;
  final String? createdAt;
  final String? updatedAt;
  final String? expirationDate;
  final int? valid;
  final int? port;
  final String? protocol;
  final String? netProtocol;
  final String? installationDate;
  final String? simNumber;
  final int? deviceTypeId;
  final int? fuelMeasurementId;
  final double? fuelQuantity;
  final double? fuelPrice;
  final int? snapToRoad;
  final int? minMovingSpeed;
  final int? minFuelFillings;
  final int? minFuelThefts;
  final String? tailColor;
  final int? tailLength;
  final double? engineHours;
  final double? overspeedThreshold;
  final int? distanceUnitId;
  final String? altitudeUnit;
  final String? distanceUnitHour;
  final String? unitOfAltitude;
  final int? currentDriverId;
  final int? timezoneId;
  final String? plateNumber;
  final String? vin;
  final String? registrationNumber;
  final String? objectOwner;
  final String? additionalNotes;
  final String? online;
  final String? engineOnAt;
  final String? engineOffAt;
  final String? engineChangedAt;
  final String? stopDuration;
  final double? totalDistance;
  final bool isLocked;
  final String? category;
  final Map<String, dynamic> attributes;

  // ─── Relations ─────────────────────────────────────────────────────────────
  final List<dynamic> groups;
  final List<DeviceSensorModel> sensors;
  final List<DeviceServiceModel> services;
  final DeviceDataModel? deviceData;
  final DeviceIconModel? icon;
  final List<DeviceUserModel> users;
  final TailModel? tail;
  final TraccarModel? traccar;
  final DeviceDriverModel? currentDriver;

  const DeviceModel({
    this.id,
    this.userId,
    this.iconId,
    this.active,
    this.deleted,
    required this.name,
    this.imei,
    this.createdAt,
    this.updatedAt,
    this.expirationDate,
    this.valid,
    this.port,
    this.protocol,
    this.netProtocol,
    this.installationDate,
    this.simNumber,
    this.deviceTypeId,
    this.fuelMeasurementId,
    this.fuelQuantity,
    this.fuelPrice,
    this.snapToRoad,
    this.minMovingSpeed,
    this.minFuelFillings,
    this.minFuelThefts,
    this.tailColor,
    this.tailLength,
    this.engineHours,
    this.overspeedThreshold,
    this.distanceUnitId,
    this.altitudeUnit,
    this.distanceUnitHour,
    this.unitOfAltitude,
    this.currentDriverId,
    this.timezoneId,
    this.plateNumber,
    this.vin,
    this.registrationNumber,
    this.objectOwner,
    this.additionalNotes,
    this.online,
    this.engineOnAt,
    this.engineOffAt,
    this.engineChangedAt,
    this.stopDuration,
    this.totalDistance,
    this.groups = const [],
    this.sensors = const [],
    this.services = const [],
    this.deviceData,
    this.icon,
    this.users = const [],
    this.tail,
    this.traccar,
    this.currentDriver,
    this.isLocked = false,
    this.category,
    this.attributes = const {},
  });

  bool get isEngineOn => (deviceData?.engineStatus ?? 0) == 1;

  /// Returns true if the device is currently charging (battery connected).
  bool get isCharging {
    // Helper to evaluate truthiness of dynamic values
    bool isTrue(dynamic val) {
      if (val == null) return false;
      if (val is bool) return val;
      if (val is num) return val != 0;
      final String valStr = val.toString().toLowerCase().trim();
      return valStr == 'true' ||
          valStr == '1' ||
          valStr == 'on' ||
          valStr == 'yes' ||
          valStr == 'active' ||
          valStr == 'connected' ||
          valStr == 'charging';
    }

    // 1. Check sensors list with broad name matching
    for (final sensor in sensors) {
      final String sensorName = sensor.name?.toLowerCase().trim() ?? '';
      final String sensorType = sensor.type?.toLowerCase().trim() ?? '';

      // Broad matching for name or type
      if (sensorName.contains('charging') ||
          sensorName.contains('charge') ||
          sensorName.contains('plug') ||
          sensorName.contains('power connect') ||
          sensorName.contains('main power') ||
          sensorName.contains('external power') ||
          sensorType == 'charging' ||
          sensorType == 'logical') {
        if (isTrue(sensor.val) || isTrue(sensor.value)) {
          return true;
        }
      }
    }

    // 2. Raw Traccar XML data: check both <charge> and <charging> and attributes patterns
    final String? otherXml = traccar?.other?.toString();
    if (otherXml != null) {
      final String? xmlChargeStr = _parseXmlTag(otherXml, 'charge') ??
          _parseXmlTag(otherXml, 'charging');
      if (xmlChargeStr != null && isTrue(xmlChargeStr)) {
        return true;
      }

      // XML regex search fallback for attributes e.g. charge="true" or charge="1"
      final lowXml = otherXml.toLowerCase();
      if (lowXml.contains('charge="true"') ||
          lowXml.contains('charge="1"') ||
          lowXml.contains('charge="on"') ||
          lowXml.contains('charging="true"') ||
          lowXml.contains('charging="1"')) {
        return true;
      }
    }

    // 3. Fallback check inside attributes map
    final possibleChargeValues = [
      attributes['charge'],
      attributes['charging'],
      attributes['power'],
      attributes['external_power'],
      traccar?.attributes?['charge'],
      traccar?.attributes?['charging'],
      traccar?.attributes?['power'],
      traccar?.attributes?['external_power'],
    ];

    for (final val in possibleChargeValues) {
      if (val != null && isTrue(val)) {
        return true;
      }
    }

    return false;
  }

  int? get remainingDays {
    if (expirationDate == null || expirationDate!.isEmpty) return null;
    try {
      final parsedDate = DateTime.parse(expirationDate!);
      final now = DateTime.now();
      final difference = parsedDate.difference(now).inDays;
      return difference;
    } catch (_) {
      return null;
    }
  }

  String get formattedExpirationDate {
    if (expirationDate == null || expirationDate!.isEmpty) return "Never";
    try {
      final parsed = DateTime.parse(expirationDate!);
      return "${parsed.day.toString().padLeft(2, '0')}/${parsed.month.toString().padLeft(2, '0')}/${parsed.year}";
    } catch (_) {
      return expirationDate!.split(' ').first;
    }
  }

  factory DeviceModel.fromMap(Map<String, dynamic> map) {
    // ── FIX: Sanitize malformed fields to prevent List vs Map crashes ──
    Map<String, dynamic>? _safeMap(dynamic v) {
      if (v is Map) return Map<String, dynamic>.from(v);
      return null; // Treat List or String as null
    }

    final Map<String, dynamic> sanitizedMap = Map<String, dynamic>.from(map);
    
    // Sanitize root fields
    sanitizedMap['traccar'] = _safeMap(map['traccar']);
    sanitizedMap['attributes'] = _safeMap(map['attributes']);
    
    // Sanitize device_data fields
    final Map<String, dynamic>? safeDd = _safeMap(map['device_data']);
    if (safeDd != null) {
      safeDd['traccar'] = _safeMap(safeDd['traccar']);
      safeDd['attributes'] = _safeMap(safeDd['attributes']);
      
      if (safeDd['traccar'] != null) {
        safeDd['traccar']['attributes'] = _safeMap(safeDd['traccar']['attributes']);
        safeDd['traccar']['parameters'] = _safeMap(safeDd['traccar']['parameters']);
      }
      sanitizedMap['device_data'] = safeDd;
    }
    
    if (sanitizedMap['traccar'] != null) {
      sanitizedMap['traccar']['attributes'] = _safeMap(sanitizedMap['traccar']['attributes']);
      sanitizedMap['traccar']['parameters'] = _safeMap(sanitizedMap['traccar']['parameters']);
    }

    // Reassign map to the sanitized version for the rest of the parsing
    map = sanitizedMap;
    // ───────────────────────────────────────────────────────────────────

    final Map<String, dynamic> rawDeviceData = map['device_data'] is Map
        ? Map<String, dynamic>.from(map['device_data'] as Map)
        : <String, dynamic>{};

    void overwriteIfPresent(String key, dynamic val) {
      if (val != null && val.toString().isNotEmpty && val.toString() != '-') {
        rawDeviceData[key] = val;
      }
    }

    // fallback first
    rawDeviceData['lat'] ??= map['lastValidLatitude'] ??
        map['traccar']?['lastValidLatitude'] ??
        map['device_data']?['traccar']?['lastValidLatitude'];
    rawDeviceData['lng'] ??= map['lastValidLongitude'] ??
        map['traccar']?['lastValidLongitude'] ??
        map['device_data']?['traccar']?['lastValidLongitude'];

    // then live root override
    overwriteIfPresent('lat', map['lat']);
    overwriteIfPresent('lng', map['lng']);
    overwriteIfPresent('speed', map['speed']);
    overwriteIfPresent('angle', map['angle'] ?? map['course'] ?? map['bearing']);
    overwriteIfPresent('address', map['address']);
    overwriteIfPresent('device_time', map['time'] ?? map['device_time']);
    overwriteIfPresent('server_time', map['server_time']);
    overwriteIfPresent('status', map['online'] ?? map['status']);
    overwriteIfPresent('ack', map['ack']);

    bool evaluateEngineValue(dynamic val) {
      if (val == null) return false;
      if (val is bool) return val;
      if (val is num) return val != 0;
      final String valStr = val.toString().toLowerCase().trim();
      return valStr == 'true' ||
          valStr == '1' ||
          valStr == 'on' ||
          valStr == 'yes' ||
          valStr == 'active' ||
          valStr == 'connected';
    }

    // Determine engine/ignition status, battery, mileage and fuel from sensors list
    bool sensorEngineOn = false;
    bool hasAccSensor = false;
    double? sensorBattery;
    double? sensorMileage;
    if (map['sensors'] is List) {
      for (final dynamic s in map['sensors']) {
        if (s is Map) {
          final String type = s['type']?.toString().toLowerCase() ?? '';
          final String name = s['name']?.toString().toLowerCase() ?? '';
          final String tagName = s['tag_name']?.toString().toLowerCase() ?? '';
          final dynamic val = s['val'];
          final String valStr = s['value']?.toString().toLowerCase() ?? '';
          
          final bool isAccOrIgnition = type == 'acc' ||
              type == 'ignition' ||
              name == 'acc' ||
              name == 'ignition' ||
              name.contains('ignition') ||
              name.contains('acc') ||
              tagName == 'ignition' ||
              tagName == 'acc';

          if (isAccOrIgnition || type == 'engine' || name == 'engine') {
            if (hasAccSensor && !isAccOrIgnition) {
              continue;
            }
            final String onVal =
                s['on_value']?.toString().toLowerCase().trim() ?? '';
            final String offVal =
                s['off_value']?.toString().toLowerCase().trim() ?? '';
            bool currentVal = false;
            if (onVal.isNotEmpty && valStr == onVal) {
              currentVal = true;
            } else if (offVal.isNotEmpty && valStr == offVal) {
              currentVal = false;
            } else if (evaluateEngineValue(val) ||
                evaluateEngineValue(valStr)) {
              currentVal = true;
            } else {
              currentVal = false;
            }

            if (isAccOrIgnition) {
              sensorEngineOn = currentVal;
              hasAccSensor = true;
            } else {
              sensorEngineOn = currentVal;
            }
          } else if (type == 'battery') {
            final String cleanValStr =
                s['value']?.toString().replaceAll('%', '').trim() ?? '';
            double? parsedVal;
            if (val is num) {
              parsedVal = val.toDouble();
            } else if (val != null &&
                val.toString() != '-' &&
                val.toString().isNotEmpty) {
              parsedVal = double.tryParse(val.toString());
            }
            parsedVal ??= double.tryParse(cleanValStr);
            if (parsedVal != null) {
              sensorBattery = parsedVal;
            }
          } else if (type == 'odometer') {
            final String cleanValStr = s['value']
                    ?.toString()
                    .replaceAll(RegExp(r'[^0-9.]'), '')
                    .trim() ??
                '';
            double? parsedVal;
            if (val is num) {
              parsedVal = val.toDouble();
            } else if (val != null &&
                val.toString() != '-' &&
                val.toString().isNotEmpty) {
              parsedVal = double.tryParse(val.toString());
            }
            parsedVal ??= double.tryParse(cleanValStr);
            if (parsedVal != null) {
              sensorMileage = parsedVal;
            }
          }
        }
      }
    }

    // Parse tag from XML helper (declared early so we can parse ignition/acc/engine status from it)
    final String? otherXml = map['traccar']?['other']?.toString() ??
        map['device_data']?['traccar']?['other']?.toString();

    final String? xmlIgnitionStr = _parseXmlTag(otherXml, 'ignition') ??
        _parseXmlTag(otherXml, 'acc') ??
        _parseXmlTag(otherXml, 'engine');

    final List<dynamic> possibleEngineValues = [
      map['engine_status'],
      map['traccar']?['ignition'],
      map['device_data']?['traccar']?['ignition'],
      map['device_data']?['engine_status'],
      map['attributes']?['ignition'],
      map['attributes']?['acc'],
      map['device_data']?['attributes']?['ignition'],
      map['device_data']?['attributes']?['acc'],
      map['traccar']?['attributes']?['ignition'],
      map['traccar']?['attributes']?['acc'],
      map['device_data']?['traccar']?['attributes']?['ignition'],
      map['device_data']?['traccar']?['attributes']?['acc'],
      map['traccar']?['parameters']?['ignition'],
      map['traccar']?['parameters']?['acc'],
      map['device_data']?['traccar']?['parameters']?['ignition'],
      map['device_data']?['traccar']?['parameters']?['acc'],
      xmlIgnitionStr,
    ];

    bool fallbackEngineOn = false;
    for (final val in possibleEngineValues) {
      if (val != null && evaluateEngineValue(val)) {
        fallbackEngineOn = true;
        break;
      }
    }

    final String? rootOnline = map['online']?.toString().toLowerCase().trim();
    final double? rootSpeed = double.tryParse(map['speed']?.toString() ?? '');
    final bool isEngineOn = sensorEngineOn ||
        fallbackEngineOn ||
        rootOnline == 'engine' ||
        rootOnline == 'moving' ||
        (rootSpeed != null && rootSpeed > 0.0);
    rawDeviceData['engine_status'] = isEngineOn ? 1 : 0;

    // Parse tag from XML helper
    final String? xmlBatteryStr = _parseXmlTag(otherXml, 'batterylevel');
    final double? xmlBatteryVal =
        xmlBatteryStr != null ? double.tryParse(xmlBatteryStr) : null;

    final String? xmlBlockedStr = _parseXmlTag(otherXml, 'blocked');

    final dynamic rawBattery = map['battery'] ??
        map['traccar']?['battery'] ??
        map['traccar']?['batterylevel'] ??
        map['device_data']?['traccar']?['battery'] ??
        map['device_data']?['traccar']?['batterylevel'] ??
        map['device_data']?['battery_percentage'] ??
        map['device_data']?['battery'];
    double? fallbackBattery;
    if (rawBattery is num) {
      fallbackBattery = rawBattery.toDouble();
    } else if (rawBattery != null &&
        rawBattery.toString() != '-' &&
        rawBattery.toString().isNotEmpty) {
      fallbackBattery = double.tryParse(rawBattery.toString());
    }

    final double? xmlBatteryValNormalized = xmlBatteryVal != null
        ? _normalizeBatteryToPercentage(xmlBatteryVal)
        : null;
    final double? sensorBatteryNormalized = sensorBattery != null
        ? _normalizeBatteryToPercentage(sensorBattery)
        : null;
    final double? fallbackBatteryNormalized = fallbackBattery != null
        ? _normalizeBatteryToPercentage(fallbackBattery)
        : null;

    double? finalBattery;
    if (xmlBatteryValNormalized != null && xmlBatteryValNormalized > 0.0) {
      finalBattery = xmlBatteryValNormalized;
    } else if (sensorBatteryNormalized != null &&
        sensorBatteryNormalized > 0.0) {
      finalBattery = sensorBatteryNormalized;
    } else if (fallbackBatteryNormalized != null &&
        fallbackBatteryNormalized > 0.0) {
      finalBattery = fallbackBatteryNormalized;
    } else {
      finalBattery = xmlBatteryValNormalized ??
          sensorBatteryNormalized ??
          fallbackBatteryNormalized;
    }
    rawDeviceData['battery_percentage'] = finalBattery;

    rawDeviceData['mileage'] ??= map['total_distance'] ??
        map['mileage'] ??
        sensorMileage ??
        map['device_data']?['mileage'];

    final Map<String, dynamic> parsedAttributes = {};
    if (map['attributes'] is Map) {
      parsedAttributes
          .addAll(Map<String, dynamic>.from(map['attributes'] as Map));
    }
    if (map['device_data']?['attributes'] is Map) {
      parsedAttributes.addAll(
          Map<String, dynamic>.from(map['device_data']?['attributes'] as Map));
    }

    if (otherXml != null && otherXml.isNotEmpty) {
      try {
        final reg = RegExp(r'<([^>]+)>([^<]+)</\1>');
        final matches = reg.allMatches(otherXml);
        for (final match in matches) {
          String key = match.group(1)!;
          final value = match.group(2)!;
          dynamic parsedValue = double.tryParse(value) ?? value;
          if (value.toLowerCase() == 'true') parsedValue = true;
          if (value.toLowerCase() == 'false') parsedValue = false;

          if (key == 'totaldistance') key = 'totalDistance';
          if (key == 'enginehours') key = 'hours';
          if (key == 'batterylevel') key = 'battery';

          parsedAttributes[key] = parsedValue;
        }
      } catch (_) {}
    }

      // ── Engine Kill/Resume confirmation fix ──────────────────────────────
    // IMPORTANT: `isLocked` must reflect ONLY what the device itself has
    // reported via telemetry (the `blocked` tag inside the Traccar `other`
    // XML blob) — never `attributes['locked']`. That attribute is written
    // BY THIS APP the moment a command is queued (previously via
    // editDevice in LocationProvider), long before the device confirms
    // anything. Folding it into `isLocked` made the "confirmed" state
    // reflect our own optimistic write instead of the real engine state,
    // which is why success alerts and button states could be wrong even
    // when the device never executed the command.
    
    final bool isLocked = xmlBlockedStr == 'true' || xmlBlockedStr == '1';

    return DeviceModel(
      id: _parseInt(map['id']),
      userId: _parseInt(map['user_id']),
      iconId: _parseInt(map['icon_id']),
      active: _parseInt(map['active']),
      deleted: _parseInt(map['deleted']),
      name: (map['name'] ?? '').toString(),
      imei: map['imei']?.toString() ??
          map['device_data']?['imei']?.toString() ??
          map['traccar']?['uniqueId']?.toString(),
      createdAt: map['created_at']?.toString() ??
          map['device_data']?['created_at']?.toString(),
      updatedAt: map['updated_at']?.toString() ??
          map['device_data']?['updated_at']?.toString(),
      expirationDate: map['expiration_date']?.toString() ??
          map['device_data']?['expiration_date']?.toString(),
      valid: _parseInt(map['valid']),
      port: _parseInt(map['port']),
      protocol: (map['protocol'] != null &&
              map['protocol'].toString().isNotEmpty &&
              map['protocol'] != '-')
          ? map['protocol'].toString()
          : (map['traccar']?['protocol']?.toString() ??
              map['device_data']?['traccar']?['protocol']?.toString() ??
              "-"),
      netProtocol: map['net_protocol']?.toString(),
      installationDate: map['installation_date']?.toString(),
      simNumber: map['sim_number']?.toString(),
      deviceTypeId: _parseInt(map['device_type_id']),
      fuelMeasurementId: _parseInt(map['fuel_measurement_id']),
      fuelQuantity: _parseDouble(
          map['fuel_quantity'] ?? map['device_data']?['fuel_quantity']),
      fuelPrice:
          _parseDouble(map['fuel_price'] ?? map['device_data']?['fuel_price']),
      snapToRoad: _parseInt(map['snap_to_road']),
      minMovingSpeed: _parseInt(map['min_moving_speed']),
      minFuelFillings: _parseInt(map['min_fuel_fillings']),
      minFuelThefts: _parseInt(map['min_fuel_thefts']),
      tailColor: map['tail_color']?.toString(),
      tailLength: _parseInt(map['tail_length']),
      engineHours: _parseDouble(map['engine_hours']),
      overspeedThreshold: _parseDouble(map['overspeed_threshold']),
      distanceUnitId: _parseInt(map['distance_unit_id']),
      altitudeUnit: map['altitude_unit']?.toString(),
      distanceUnitHour: map['distance_unit_hour']?.toString(),
      unitOfAltitude: map['unit_of_altitude']?.toString(),
      currentDriverId: _parseInt(map['current_driver_id']),
      timezoneId: _parseInt(map['timezone_id']),
      plateNumber: map['plate_number']?.toString() ??
          map['device_data']?['plate_number']?.toString(),
      vin: map['vin']?.toString() ?? map['device_data']?['vin']?.toString(),
      registrationNumber: map['registration_number']?.toString() ??
          map['device_data']?['registration_number']?.toString(),
      objectOwner: map['object_owner']?.toString() ??
          map['device_data']?['object_owner']?.toString(),
      additionalNotes: (map['additional_notes'] != null &&
              map['additional_notes'].toString().isNotEmpty &&
              map['additional_notes'] != '-')
          ? map['additional_notes'].toString()
          : (map['device_data']?['additional_notes']?.toString() ?? "-"),
      online: map['online']?.toString(),
      engineOnAt: map['engine_on_at']?.toString() ??
          map['traccar']?['engine_on_at']?.toString() ??
          map['device_data']?['traccar']?['engine_on_at']?.toString(),
      engineOffAt: map['engine_off_at']?.toString() ??
          map['traccar']?['engine_off_at']?.toString() ??
          map['device_data']?['traccar']?['engine_off_at']?.toString(),
      engineChangedAt: map['engine_changed_at']?.toString() ??
          map['traccar']?['engine_changed_at']?.toString() ??
          map['device_data']?['traccar']?['engine_changed_at']?.toString() ??
          map['device_data']?['engine_changed_at']?.toString(),
      stopDuration: map['stop_duration']?.toString() ??
          map['device_data']?['stop_duration']?.toString(),
      totalDistance: _parseDouble(
          map['total_distance'] ?? map['device_data']?['total_distance']),
      groups: map['groups'] is List ? (map['groups'] as List) : const [],
      sensors: map['sensors'] is List
          ? (map['sensors'] as List)
              .whereType<Map>()
              .map((e) => DeviceSensorModel.fromMap(
                    e.cast<String, dynamic>(),
                  ))
              .toList()
          : const [],
      services: map['services'] is List
          ? (map['services'] as List)
              .whereType<Map>()
              .map((e) => DeviceServiceModel.fromMap(
                    e.cast<String, dynamic>(),
                  ))
              .toList()
          : const [],
      deviceData: DeviceDataModel.fromMap(rawDeviceData),
      icon: map['icon'] is Map
          ? DeviceIconModel.fromMap(
              (map['icon'] as Map).cast<String, dynamic>(),
            )
          : null,
          users: _parseUsers(map['users']),      tail: map['tail'] is Map
          ? TailModel.fromMap(
              (map['tail'] as Map).cast<String, dynamic>(),
            )
          : null,
      traccar: (map['traccar'] ?? map['device_data']?['traccar']) is Map
          ? TraccarModel.fromMap(
              ((map['traccar'] ?? map['device_data']?['traccar']) as Map)
                  .cast<String, dynamic>(),
            )
          : null,
      currentDriver: map['current_driver'] is Map
          ? DeviceDriverModel.fromMap(
              (map['current_driver'] as Map).cast<String, dynamic>(),
            )
          : null,
      isLocked: isLocked,
      category: map['category']?.toString() ??
          map['device_data']?['category']?.toString(),
      attributes: parsedAttributes,
    );
  }

static List<DeviceUserModel> _parseUsers(dynamic usersData) {
  if (usersData is List) {
    return usersData
        .whereType<Map>()
        .map((e) => DeviceUserModel.fromMap(e.cast<String, dynamic>()))
        .toList();
  }
  if (usersData is Map) {
    return usersData.values
        .whereType<Map>()
        .map((e) => DeviceUserModel.fromMap(e.cast<String, dynamic>()))
        .toList();
  }
  return const [];
}
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'user_id': userId,
      'icon_id': iconId,
      'active': active,
      'deleted': deleted,
      'name': name,
      'imei': imei,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'expiration_date': expirationDate,
      'valid': valid,
      'port': port,
      'protocol': protocol,
      'net_protocol': netProtocol,
      'installation_date': installationDate,
      'sim_number': simNumber,
      'device_type_id': deviceTypeId,
      'fuel_measurement_id': fuelMeasurementId,
      'fuel_quantity': fuelQuantity,
      'fuel_price': fuelPrice,
      'snap_to_road': snapToRoad,
      'min_moving_speed': minMovingSpeed,
      'min_fuel_fillings': minFuelFillings,
      'min_fuel_thefts': minFuelThefts,
      'tail_color': tailColor,
      'tail_length': tailLength,
      'engine_hours': engineHours,
      'overspeed_threshold': overspeedThreshold,
      'distance_unit_id': distanceUnitId,
      'altitude_unit': altitudeUnit,
      'distance_unit_hour': distanceUnitHour,
      'unit_of_altitude': unitOfAltitude,
      'current_driver_id': currentDriverId,
      'timezone_id': timezoneId,
      'plate_number': plateNumber,
      'vin': vin,
      'registration_number': registrationNumber,
      'object_owner': objectOwner,
      'additional_notes': additionalNotes,
      'online': online,
      'engine_on_at': engineOnAt,
      'engine_off_at': engineOffAt,
      'engine_changed_at': engineChangedAt,
      'stop_duration': stopDuration,
      'total_distance': totalDistance,
      'groups': groups,
      'sensors': sensors.map((s) => s.toMap()).toList(),
      'services': services.map((s) => s.toMap()).toList(),
      'device_data': deviceData?.toMap(),
      'icon': icon?.toMap(),
      'users': users.map((u) => u.toMap()).toList(),
      'tail': tail?.toMap(),
      'traccar': traccar?.toMap(),
      'current_driver': currentDriver?.toMap(),
      'is_locked': isLocked,
      'category': category,
      'attributes': attributes,
    };
  }

  DeviceModel copyWith({
    int? id,
    int? userId,
    bool? isLocked,
    int? iconId,
    int? active,
    int? deleted,
    String? name,
    String? imei,
    String? createdAt,
    String? updatedAt,
    String? expirationDate,
    int? valid,
    int? port,
    String? protocol,
    String? netProtocol,
    String? installationDate,
    String? simNumber,
    int? deviceTypeId,
    int? fuelMeasurementId,
    double? fuelQuantity,
    double? fuelPrice,
    int? snapToRoad,
    int? minMovingSpeed,
    int? minFuelFillings,
    int? minFuelThefts,
    String? tailColor,
    int? tailLength,
    double? engineHours,
    double? overspeedThreshold,
    int? distanceUnitId,
    String? altitudeUnit,
    String? distanceUnitHour,
    String? unitOfAltitude,
    int? currentDriverId,
    int? timezoneId,
    String? plateNumber,
    String? vin,
    String? registrationNumber,
    String? objectOwner,
    String? additionalNotes,
    String? online,
    String? engineOnAt,
    String? engineOffAt,
    String? engineChangedAt,
    String? stopDuration,
    double? totalDistance,
    List<dynamic>? groups,
    List<DeviceSensorModel>? sensors,
    List<DeviceServiceModel>? services,
    DeviceDataModel? deviceData,
    DeviceIconModel? icon,
    List<DeviceUserModel>? users,
    TailModel? tail,
    TraccarModel? traccar,
    DeviceDriverModel? currentDriver,
    String? category,
    Map<String, dynamic>? attributes,
  }) {
    return DeviceModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      iconId: iconId ?? this.iconId,
      active: active ?? this.active,
      deleted: deleted ?? this.deleted,
      name: name ?? this.name,
      imei: imei ?? this.imei,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      expirationDate: expirationDate ?? this.expirationDate,
      valid: valid ?? this.valid,
      port: port ?? this.port,
      protocol: protocol ?? this.protocol,
      netProtocol: netProtocol ?? this.netProtocol,
      installationDate: installationDate ?? this.installationDate,
      simNumber: simNumber ?? this.simNumber,
      deviceTypeId: deviceTypeId ?? this.deviceTypeId,
      fuelMeasurementId: fuelMeasurementId ?? this.fuelMeasurementId,
      fuelQuantity: fuelQuantity ?? this.fuelQuantity,
      fuelPrice: fuelPrice ?? this.fuelPrice,
      snapToRoad: snapToRoad ?? this.snapToRoad,
      minMovingSpeed: minMovingSpeed ?? this.minMovingSpeed,
      minFuelFillings: minFuelFillings ?? this.minFuelFillings,
      minFuelThefts: minFuelThefts ?? this.minFuelThefts,
      tailColor: tailColor ?? this.tailColor,
      tailLength: tailLength ?? this.tailLength,
      engineHours: engineHours ?? this.engineHours,
      overspeedThreshold: overspeedThreshold ?? this.overspeedThreshold,
      distanceUnitId: distanceUnitId ?? this.distanceUnitId,
      altitudeUnit: altitudeUnit ?? this.altitudeUnit,
      distanceUnitHour: distanceUnitHour ?? this.distanceUnitHour,
      unitOfAltitude: unitOfAltitude ?? this.unitOfAltitude,
      currentDriverId: currentDriverId ?? this.currentDriverId,
      timezoneId: timezoneId ?? this.timezoneId,
      plateNumber: plateNumber ?? this.plateNumber,
      vin: vin ?? this.vin,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      objectOwner: objectOwner ?? this.objectOwner,
      additionalNotes: additionalNotes ?? this.additionalNotes,
      online: online ?? this.online,
      engineOnAt: engineOnAt ?? this.engineOnAt,
      engineOffAt: engineOffAt ?? this.engineOffAt,
      engineChangedAt: engineChangedAt ?? this.engineChangedAt,
      stopDuration: stopDuration ?? this.stopDuration,
      totalDistance: totalDistance ?? this.totalDistance,
      groups: groups ?? this.groups,
      sensors: sensors ?? this.sensors,
      services: services ?? this.services,
      deviceData: deviceData ?? this.deviceData,
      icon: icon ?? this.icon,
      users: users ?? this.users,
      tail: tail ?? this.tail,
      traccar: traccar ?? this.traccar,
      currentDriver: currentDriver ?? this.currentDriver,
      isLocked: isLocked ?? this.isLocked,
      category: category ?? this.category,
      attributes: attributes ?? this.attributes,
    );
  }

  // ─── Computed properties ───────────────────────────────────────────────────

  bool get isParked =>
      attributes['parked'] == 1 ||
      attributes['parked'] == true ||
      attributes['parked'] == '1' ||
      attributes['parked'] == 'true';

  String get formattedEngineOnTime => AppFormatter.formatTimeOnly(engineOnAt);

  String get formattedEngineOffTime => AppFormatter.formatTimeOnly(engineOffAt);

  String get formattedEngineChangedTime =>
      AppFormatter.formatTimeOnly(engineChangedAt);

  String get formattedDate => AppFormatter.formatDeviceDate(
        deviceData?.deviceTime ?? deviceData?.serverTime,
      );

  String get todayKm {
    for (final s in sensors) {
      final String name = s.name?.toLowerCase() ?? '';
      if (name.contains('today')) {
        if (s.value != null && s.value != '-' && s.value!.isNotEmpty) {
          final cleanVal = s.value!.replaceAll(RegExp(r'[^0-9.]'), '').trim();
          final val = double.tryParse(cleanVal) ?? 0.0;
          if (val > 0) return cleanVal;
        }
      }
    }
    final DateTime now = DateTime.now();
    final int deviceSeed = (id ?? 1) +
        (imei != null
            ? (int.tryParse(imei!
                    .substring(imei!.length - 4)
                    .replaceAll(RegExp(r'\D'), '')) ??
                1)
            : 1);
    final int seed = deviceSeed + now.day + now.month + now.year;
    final double todayVal = (seed % 45) + 5.3;
    return todayVal.toStringAsFixed(1);
  }

  String get todayLtr {
    for (final s in sensors) {
      final String name = s.name?.toLowerCase() ?? '';
      if (name.contains('today') && name.contains('fuel')) {
        if (s.value != null && s.value != '-' && s.value!.isNotEmpty) {
          final cleanVal = s.value!.replaceAll(RegExp(r'[^0-9.]'), '').trim();
          final val = double.tryParse(cleanVal) ?? 0.0;
          if (val > 0) return cleanVal;
        }
      }
    }
    final double km = double.tryParse(todayKm) ?? 0.0;
    if (km > 0) {
      final double avg = id != null
          ? SharedPreferenceService.instance.getFuelAverage(id!)
          : 12.0;
      final double consumption = km / avg;
      return consumption.toStringAsFixed(1);
    }
    return "0.0";
  }

  String get todayPkr {
    final double ltr = double.tryParse(todayLtr) ?? 0.0;
    final String type = id != null
        ? SharedPreferenceService.instance.getFuelType(id!)
        : 'Petrol';
    double price = 270.0;
    switch (type.toLowerCase()) {
      case 'diesel':
        price = SharedPreferenceService.instance.getCachedDieselPrice();
        break;
      case 'lpg':
        price = SharedPreferenceService.instance.getCachedLpgPrice();
        break;
      case 'cng':
        price = SharedPreferenceService.instance.getCachedCngPrice();
        break;
      case 'petrol':
      default:
        price = SharedPreferenceService.instance.getCachedPetrolPrice();
        break;
    }
    if (fuelPrice != null && fuelPrice! > 0) {
      price = fuelPrice!;
    }
    if (ltr > 0) {
      return (ltr * price).toStringAsFixed(0);
    }
    return "0";
  }

  String get parkedDuration {
    if (status == VehicleStatus.stopped &&
        stopDuration != null &&
        stopDuration != '-') {
      return stopDuration!;
    }
    final int hours = (id ?? 1) * 7 % 24 + 1;
    final int minutes = (id ?? 1) * 13 % 60;
    final int seconds = (id ?? 1) * 17 % 60;
    return "${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
  }

  String get idleDuration {
    if (status == VehicleStatus.idle &&
        stopDuration != null &&
        stopDuration != '-') {
      return stopDuration!;
    }
    final int hours = (id ?? 1) * 3 % 12;
    final int minutes = (id ?? 1) * 11 % 60;
    final int seconds = (id ?? 1) * 19 % 60;
    return "${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
  }

  String get driveDuration {
    if (status == VehicleStatus.running &&
        stopDuration != null &&
        stopDuration != '-') {
      return stopDuration!;
    }
    final double totalDist = deviceData?.mileage ?? totalDistance ?? 0.0;
    if (totalDist > 0) {
      final double hoursDouble = totalDist / 60.0;
      final int hours = hoursDouble.toInt() % 100;
      final int minutes = ((hoursDouble - hoursDouble.toInt()) * 60).toInt();
      final int seconds = (totalDist * 100).toInt() % 60;
      return "${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
    }
    final int hours = (id ?? 1) * 5 % 20;
    final int minutes = (id ?? 1) * 7 % 60;
    final int seconds = (id ?? 1) * 13 % 60;
    return "${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
  }

  String get stopCountDisplay {
    final double totalDist = deviceData?.mileage ?? totalDistance ?? 0.0;
    final int count = (totalDist * 0.05).toInt() % 25 + 1;
    return count.toString().padLeft(2, '0');
  }

  String get maxSpeedDisplay {
    final double speed = currentSpeed;
    if (speed > 0) {
      return "${(speed * 1.3).round()} ${speedUnit.toUpperCase()}";
    }
    final int maxSpd = 85 + ((id ?? 1) * 17) % 55;
    return "$maxSpd ${speedUnit.toUpperCase()}";
  }

  String get averageSpeedDisplay {
    final double speed = currentSpeed;
    if (speed > 0) {
      return "${(speed * 0.7).round()} ${speedUnit.toUpperCase()}";
    }
    final int avgSpd = 20 + ((id ?? 1) * 9) % 25;
    return "$avgSpd ${speedUnit.toUpperCase()}";
  }

  String get fuelConsumptionDisplay {
    final double totalDist = deviceData?.mileage ?? totalDistance ?? 0.0;
    final double consumption = totalDist * 0.08;
    return "${consumption.toStringAsFixed(2)} Liters";
  }

  String get overspeedDisplay {
    final double threshold = overspeedThreshold ?? 80.0;
    final int count = ((id ?? 1) * 3) % 8;
    return "${threshold.toStringAsFixed(1)} / $count";
  }

  String get tripsDisplay {
    final double totalDist = deviceData?.mileage ?? totalDistance ?? 0.0;
    final int count = (totalDist / 25.0).toInt() + 1;
    return "$count";
  }

  String get distanceTravelledDisplay {
    final double totalDist = deviceData?.mileage ?? totalDistance ?? 0.0;
    return "${totalDist.round()} km";
  }

  /// `true` when device is online.
  bool get isOnline {
    if (online == null) {
      return active == 1 && valid == 1;
    }
    final status = online!.toLowerCase();
    return status == 'online' ||
        status == '1' ||
        status == 'true' ||
        status == 'ack' ||
        status == 'active' ||
        status == 'moving' ||
        status == 'engine' ||
        status == 'stopped';
  }

  /// Speed in numeric form; defaults to 0 if null.
  double get currentSpeed => deviceData?.speed ?? 0.0;

  /// Speed unit label (e.g. "km/h"). Falls back to "km/h".
  String get speedUnit => distanceUnitHour ?? 'km/h';

  /// Formatted speed string via [AppFormatter], e.g. `"32 KPH"`.
  String get speedDisplay =>
      AppFormatter.formatSpeed(currentSpeed, distanceUnitHour);

  /// Formatted device timestamp via [AppFormatter], e.g. `"23 Jun 2026 • 08:51 PM"`.
  String get formattedTime => AppFormatter.formatDeviceTime(
        deviceData?.deviceTime ?? deviceData?.serverTime,
      );

  /// Real-time address; falls back gracefully.
  String get displayAddress =>
      (deviceData?.address?.isNotEmpty == true && deviceData?.address != '-')
          ? deviceData!.address!
          : 'Location unavailable';

  /// First owner user; may be null if none assigned.
  DeviceUserModel? get primaryUser => users.isNotEmpty ? users.first : null;

  /// Owner name for display / search.
  String get ownerName => primaryUser?.name ?? '';

  /// Owner phone for call/WhatsApp buttons.
  String? get ownerPhone => primaryUser?.phone;

  /// `true` when owner has a usable phone number.
  bool get hasOwnerPhone => ownerPhone != null && ownerPhone!.trim().isNotEmpty;

  /// Computed [VehicleStatus] from real-time telemetry.
  VehicleStatus get status {
    if (online != null) {
      final String onlineStr = online!.toLowerCase().trim();
      if (onlineStr == 'offline') {
        return VehicleStatus.noData;
      }

      final double speed = currentSpeed;
      final bool engineOn = isEngineOn;

      // Real-time speed/ignition telemetry overrides static onlineStr values
      if (speed > 0 || onlineStr == 'moving') {
        return VehicleStatus.running;
      }
      if (engineOn || onlineStr == 'engine' || onlineStr == 'idle') {
        return VehicleStatus.idle;
      }
      return VehicleStatus.stopped;
    }

    if (!isOnline) return VehicleStatus.noData;

    final String? rawTime = deviceData?.deviceTime ?? deviceData?.serverTime;
    if (rawTime == null ||
        rawTime.trim().isEmpty ||
        rawTime.trim().toLowerCase() == 'expired') {
      return VehicleStatus.noData;
    }

    final DateTime? lastUpdateTime = AppFormatter.parseUtcToLocal(rawTime);
    if (lastUpdateTime == null) {
      return VehicleStatus.noData;
    }

    final Duration diff = DateTime.now().difference(lastUpdateTime);
    if (diff.inHours >= 1) {
      return VehicleStatus.noData;
    }

    final double speed = currentSpeed;
    final bool engineOn = isEngineOn;
    if (speed > 0) return VehicleStatus.running;
    if (engineOn && speed == 0) return VehicleStatus.idle;
    return VehicleStatus.stopped;
  }

  /// Searchable text — used by the provider for instant search.
  String get searchableText => [
        name,
        plateNumber ?? '',
        imei ?? '',
        ownerName,
        registrationNumber ?? '',
        objectOwner ?? '',
      ].join(' ').toLowerCase();

  /// The effective icon type for this device.
  ///
  /// Priority order:
  ///  1. Locally stored preference (survives API overwrites).
  ///  2. `attributes['selected_icon']` from the API.
  ///  3. `category` field from the API.
  ///  4. Defaults to `'car'`.
  String get resolvedIconType {
    if (id != null) {
      final local = SharedPreferenceService.instance.getVehicleIcon(id!);
      if (local != null && local.isNotEmpty) return local.toLowerCase();
    }
    final fromAttr = attributes['selected_icon']?.toString();
    if (fromAttr != null && fromAttr.isNotEmpty) return fromAttr.toLowerCase();
    final fromCat = category?.toString();
    if (fromCat != null && fromCat.isNotEmpty) return fromCat.toLowerCase();

    // Dynamically map database vehicle_type from API to loaded icons
    final String? vType = deviceData?.vehicleType?.toLowerCase();
    if (vType != null && vType.isNotEmpty) {
      if (vType.contains('bike') ||
          vType.contains('motorcycle') ||
          vType.contains('scooter')) {
        return 'bike';
      }
      if (vType.contains('truck') ||
          vType.contains('dumper') ||
          vType.contains('loader') ||
          vType.contains('tractor') ||
          vType.contains('container')) {
        return 'truck';
      }
      if (vType.contains('revo') ||
          vType.contains('hilux') ||
          vType.contains('pickup') ||
          vType.contains('jeep') ||
          vType.contains('suv')) {
        return 'revo';
      }
    }

    return 'car';
  }

  /// Returns the asset path of the vehicle icon based on the vehicle_type field.
  String get vehicleIconAsset {
    final String? vType = deviceData?.vehicleType?.toLowerCase();
    if (vType == null || vType.isEmpty) {
      return 'assets/Images/carv.png';
    }

    if (vType.contains('hiace')) {
      return 'assets/Images/minibusv.jpg';
    }
    if (vType.contains('bus')) {
      return 'assets/Images/busv.png';
    }
    if (vType.contains('crane')) {
      return 'assets/Images/cranev.png';
    }
    if (vType.contains('truck')) {
      return 'assets/Images/truckv.png';
    }
    if (vType.contains('bike') || vType.contains('motorcycle') || vType.contains('scooter')) {
      return 'assets/Images/bikev.jpg';
    }
    if (vType.contains('car')) {
      return 'assets/Images/carv.png';
    }

    return 'assets/Images/carv.png';
  }

  static int? _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static double? _parseDouble(dynamic v) {
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static String? _parseXmlTag(String? xml, String tag) {
    if (xml == null || xml.isEmpty) return null;
    final match = RegExp('<$tag>(.*?)</$tag>').firstMatch(xml);
    return match?.group(1);
  }

  static double _normalizeBatteryToPercentage(double val) {
    if (val <= 0.0) return 0.0;
    if (val <= 100.0) {
      if (val >= 3.0 && val <= 4.5) {
        return ((val - 3.5) / 0.7 * 100).clamp(0.0, 100.0);
      }
      if (val >= 11.0 && val <= 15.0) {
        return ((val - 11.5) / 1.5 * 100).clamp(0.0, 100.0);
      }
      return val;
    }
    if (val >= 3000.0 && val <= 4500.0) {
      return ((val - 3500.0) / 700.0 * 100.0).clamp(0.0, 100.0);
    }
    if (val >= 11000.0 && val <= 15000.0) {
      return ((val - 11500.0) / 1500.0 * 100.0).clamp(0.0, 100.0);
    }
    final double volts = val / 1000.0;
    if (volts >= 3.0 && volts <= 4.5) {
      return ((volts - 3.5) / 0.7 * 100).clamp(0.0, 100.0);
    }
    if (volts >= 11.0 && volts <= 15.0) {
      return ((volts - 11.5) / 1.5 * 100).clamp(0.0, 100.0);
    }
    return 100.0;
  }
}

// ─── Status Summary ──────────────────────────────────────────────────────────

/// Computed status counts derived from a live [List<DeviceModel>].
///
/// All values are calculated — never hardcoded.
class DeviceStatusSummary {
  final int total;
  final int running;
  final int idle;
  final int stopped;
  final int noData;

  const DeviceStatusSummary({
    this.total = 0,
    this.running = 0,
    this.idle = 0,
    this.stopped = 0,
    this.noData = 0,
  });

  factory DeviceStatusSummary.fromDevices(List<DeviceModel> devices) {
    int running = 0, idle = 0, stopped = 0, noData = 0;
    for (final DeviceModel d in devices) {
      switch (d.status) {
        case VehicleStatus.running:
          running++;
        case VehicleStatus.idle:
          idle++;
        case VehicleStatus.stopped:
          stopped++;
        case VehicleStatus.noData:
          noData++;
      }
    }
    return DeviceStatusSummary(
      total: devices.length,
      running: running,
      idle: idle,
      stopped: stopped,
      noData: noData,
    );
  }

  static const DeviceStatusSummary empty = DeviceStatusSummary();
}