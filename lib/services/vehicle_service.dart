import 'dart:developer';
import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/api_service.dart';
import 'package:track_master/utils/app_exception.dart';

/// Handles all device/vehicle API calls.
///
/// Rules:
///  - Uses [ApiService] exclusively — never imports Dio.
///  - Returns typedus models only — never raw Maps or JSON.
///  - Reads [user_api_hash] from [SharedPreferenceService] — never hardcodes.
///  - Contains zero business logic, zero UI logic, zero state management.
class VehicleService {
  VehicleService._();

  static final VehicleService instance = VehicleService._();

  // ─── Get Devices ──────────────────────────────────────────────────────────

  /// GET [ApiConstants.getDevices]
  ///
  /// Returns a [List<DeviceModel>] on success.
  /// Throws [AppException] on any failure (propagated from [ApiService]).
  Future<List<DeviceModel>> getDevices() async {
    final String? hash = SharedPreferenceService.instance.getApiHash();

    if (hash == null || hash.isEmpty) {
      throw const AppException(
        'Session expired. Please log in again.',
        statusCode: 401,
      );
    }

    final dynamic raw = await ApiService.instance.getRaw(
      ApiConstants.getDevices,
      queryParameters: <String, dynamic>{
        'user_api_hash': hash,
      },
    );

    // Extract user details from raw response dynamically
    try {
      String? foundEmail;
      String? foundName;

      if (raw is List) {
        for (var item in raw) {
          if (item is Map) {
            foundName ??= item['owner_name']?.toString() ??
                item['device_data']?['owner_name']?.toString();
            final usersData = item['users'];
            if (usersData is Map) {
              for (var u in usersData.values) {
                if (u is Map &&
                    u['email'] != null &&
                    u['email'].toString().contains('@')) {
                  foundEmail = u['email'].toString();
                  break;
                }
              }
            } else if (usersData is List) {
              for (var u in usersData) {
                if (u is Map &&
                    u['email'] != null &&
                    u['email'].toString().contains('@')) {
                  foundEmail = u['email'].toString();
                  break;
                }
              }
            }
          }
          if (foundEmail != null && foundName != null) break;
        }
      } else if (raw is Map) {
        final dynamic inner = raw['devices'] ??
            raw['data'] ??
            raw['result'] ??
            raw['items'] ??
            raw;
        Iterable items = [];
        if (inner is List) {
          items = inner;
        } else if (inner is Map) {
          items = inner.values;
        }
        for (var item in items) {
          if (item is Map) {
            final nestedItems = item['devices'] ?? item['items'];
            if (nestedItems is List) {
              for (var nested in nestedItems) {
                if (nested is Map) {
                  foundName ??= nested['owner_name']?.toString() ??
                      nested['device_data']?['owner_name']?.toString();
                  final uData = nested['users'];
                  if (uData is Map) {
                    for (var u in uData.values) {
                      if (u is Map &&
                          u['email'] != null &&
                          u['email'].toString().contains('@')) {
                        foundEmail = u['email'].toString();
                        break;
                      }
                    }
                  } else if (uData is List) {
                    for (var u in uData) {
                      if (u is Map &&
                          u['email'] != null &&
                          u['email'].toString().contains('@')) {
                        foundEmail = u['email'].toString();
                        break;
                      }
                    }
                  }
                }
                if (foundEmail != null && foundName != null) break;
              }
            } else {
              foundName ??= item['owner_name']?.toString() ??
                  item['device_data']?['owner_name']?.toString();
              final uData = item['users'];
              if (uData is Map) {
                for (var u in uData.values) {
                  if (u is Map &&
                      u['email'] != null &&
                      u['email'].toString().contains('@')) {
                    foundEmail = u['email'].toString();
                    break;
                  }
                }
              } else if (uData is List) {
                for (var u in uData) {
                  if (u is Map &&
                      u['email'] != null &&
                      u['email'].toString().contains('@')) {
                    foundEmail = u['email'].toString();
                    break;
                  }
                }
              }
            }
          }
          if (foundEmail != null && foundName != null) break;
        }
      }

      if (foundEmail != null && foundEmail.isNotEmpty) {
        await SharedPreferenceService.instance.saveUserEmail(foundEmail);
      }
      if (foundName != null && foundName.isNotEmpty) {
        await SharedPreferenceService.instance.saveUserName(foundName);
      }
    } catch (e) {
      log('Error auto-extracting user details from raw get_devices: $e');
    }

    List<DeviceModel> devices = [];

    // GPSWOX can return devices nested under groups (using "items" or "devices" key). We extract all.
    if (raw is List) {
      bool isGroupList = false;
      for (final dynamic item in raw) {
        if (item is Map) {
          final dynamic groupDevices = item['devices'] ?? item['items'];
          if (groupDevices is List) {
            isGroupList = true;
            devices.addAll(_parseList(groupDevices));
          }
        }
      }
      if (!isGroupList) {
        devices = _parseList(raw);
      }
    } else if (raw is Map) {
      final dynamic inner =
          raw['devices'] ?? raw['data'] ?? raw['result'] ?? raw['items'];
      if (inner is List) {
        bool isGroupList = false;
        for (final dynamic item in inner) {
          if (item is Map) {
            final dynamic groupDevices = item['devices'] ?? item['items'];
            if (groupDevices is List) {
              isGroupList = true;
              devices.addAll(_parseList(groupDevices));
            }
          }
        }
        if (!isGroupList) {
          devices = _parseList(inner);
        }
      } else {
        final List<dynamic> mapValues = raw.values.toList();
        bool isGroupMap = false;
        for (final dynamic item in mapValues) {
          if (item is Map) {
            final dynamic groupDevices = item['devices'] ?? item['items'];
            if (groupDevices is List) {
              isGroupMap = true;
              devices.addAll(_parseList(groupDevices));
            }
          }
        }
        if (!isGroupMap) {
          devices = _parseList(mapValues);
        }
      }
    }

    // Determine the raw devices array length for logging (total count of devices before model mapping)
    int devicesArrayLength = 0;
    if (raw is List) {
      bool hasNested = false;
      for (final dynamic item in raw) {
        if (item is Map) {
          final dynamic groupDevices = item['devices'] ?? item['items'];
          if (groupDevices is List) {
            hasNested = true;
            devicesArrayLength += groupDevices.length;
          }
        }
      }
      if (!hasNested) {
        devicesArrayLength = raw.length;
      }
    } else if (raw is Map) {
      final dynamic inner =
          raw['devices'] ?? raw['data'] ?? raw['result'] ?? raw['items'];
      if (inner is List) {
        bool hasNested = false;
        for (final dynamic item in inner) {
          if (item is Map) {
            final dynamic groupDevices = item['devices'] ?? item['items'];
            if (groupDevices is List) {
              hasNested = true;
              devicesArrayLength += groupDevices.length;
            }
          }
        }
        if (!hasNested) {
          devicesArrayLength = inner.length;
        }
      } else {
        devicesArrayLength = raw.keys.length;
      }
    }

    // log('================ DEBUG LOGS ================');
    // log('User API Hash        : $hash');
    // log('Request URL          : ${ApiConstants.baseUrl}${ApiConstants.getDevices}?user_api_hash=$hash');
    // log('Status Code          : 200');
    // log('Raw Response         : $raw');
    // log('Devices Array Length : $devicesArrayLength');
    // log('Parsed Device Count  : ${devices.length}');
    // log('============================================');

    return devices;
  }

  List<DeviceModel> _parseList(List<dynamic> list) {
    return list
        .whereType<Map>()
        .map((e) => DeviceModel.fromMap(e.cast<String, dynamic>()))
        .toList();
  }

  /// Sends a GPRS command to the device (e.g. engineStop, engineResume).
  Future<bool> sendGprsCommand(int deviceId, String type) async {
    final String? hash = SharedPreferenceService.instance.getApiHash();
    if (hash == null || hash.isEmpty) {
      throw const AppException(
        'Session expired. Please log in again.',
        statusCode: 401,
      );
    }

    final response = await ApiService.instance.post(
      ApiConstants.sendGprsCommand,
      queryParameters: <String, dynamic>{
        'user_api_hash': hash,
        'lang': 'en',
      },
      data: <String, dynamic>{
        'device_id': deviceId,
        'type': type,
      },
    );

    final status = response['status'];
    return status == 1 || status == '1';
  }

  /// Updates a device (e.g. settings, category, attributes) on the backend.
  Future<bool> editDevice({
    required DeviceModel vehicle,
    required Map<String, dynamic> attributes,
    String? category,
  }) async {
    final String? hash = SharedPreferenceService.instance.getApiHash();
    if (hash == null || hash.isEmpty) {
      throw const AppException(
        'Session expired. Please log in again.',
        statusCode: 401,
      );
    }

    final payload = <String, dynamic>{
      'id': vehicle.id,
      'device_id': vehicle.id,
      'name': vehicle.name,
      'imei': vehicle.imei,
      'unique_id': vehicle.imei,
      'attributes': attributes,
      'category': category ?? vehicle.category ?? 'default',
      'fuel_measurement_id': vehicle.fuelMeasurementId ?? 1,
      'fuel_quantity': vehicle.fuelQuantity ?? 0.00,
      'fuel_price': vehicle.fuelPrice ?? 0.00,
      'sim_number': vehicle.simNumber ?? '',
      'plate_number': vehicle.plateNumber ?? '',
      'vin': vehicle.vin ?? '',
      'registration_number': vehicle.registrationNumber ?? '',
      'object_owner': vehicle.objectOwner ?? '',
      'additional_notes': vehicle.additionalNotes ?? '',
      'active': vehicle.active ?? 1,
      'icon_id': vehicle.iconId ?? 0,
      'tail_color': vehicle.tailColor ?? '#00FF00',
      'tail_length': vehicle.tailLength ?? 5,
      'min_moving_speed': vehicle.minMovingSpeed ?? 1,
      'min_fuel_fillings': vehicle.minFuelFillings ?? 10,
      'min_fuel_thefts': vehicle.minFuelThefts ?? 6,
    };

    final response = await ApiService.instance.post(
      '/edit_device',
      queryParameters: <String, dynamic>{
        'user_api_hash': hash,
      },
      data: payload,
    );

    final status = response['status'];
    if (status != null) {
      return status == 1 || status == '1';
    }
    return true;
  }
}
