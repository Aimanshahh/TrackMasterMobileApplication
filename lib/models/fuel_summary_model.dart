class FuelVehicleSummary {
  final int deviceId;
  final String deviceName;
  final double? fuelConsumed;
  final double? fuelAvg;
  final double? fuelStart;
  final double? fuelEnd;
  final int? refuelCount;
  final int? theftCount;

  FuelVehicleSummary({
    required this.deviceId,
    required this.deviceName,
    this.fuelConsumed,
    this.fuelAvg,
    this.fuelStart,
    this.fuelEnd,
    this.refuelCount,
    this.theftCount,
  });

  factory FuelVehicleSummary.fromMap(Map<String, dynamic> map, int deviceId, String deviceName) {
    return FuelVehicleSummary(
      deviceId: deviceId,
      deviceName: deviceName,
      fuelConsumed: _parseDouble(map['fuel_consumpted'] ?? map['fuel_consumption'] ?? map['fuel_consumed']),
      fuelAvg: _parseDouble(map['fuel_avg'] ?? map['fuel_average']),
      fuelStart: _parseDouble(map['fuel_start'] ?? map['fuel_starting']),
      fuelEnd: _parseDouble(map['fuel_end'] ?? map['fuel_ending']),
      refuelCount: _parseInt(map['refuel_count'] ?? map['refuels']),
      theftCount: _parseInt(map['theft_count'] ?? map['thefts'] ?? map['fuel_theft_count']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'device_id': deviceId,
      'device_name': deviceName,
      'fuel_consumpted': fuelConsumed,
      'fuel_avg': fuelAvg,
      'fuel_start': fuelStart,
      'fuel_end': fuelEnd,
      'refuel_count': refuelCount,
      'theft_count': theftCount,
    };
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      if (value.toLowerCase() == 'n/a' || value.trim().isEmpty) return null;
      return double.tryParse(value);
    }
    return null;
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toInt();
    if (value is String) {
      if (value.toLowerCase() == 'n/a' || value.trim().isEmpty) return null;
      return int.tryParse(value);
    }
    return null;
  }
}

class FuelSummaryResponse {
  final bool status;
  final String message;
  final List<FuelVehicleSummary> summaries;

  FuelSummaryResponse({
    required this.status,
    required this.message,
    required this.summaries,
  });

  factory FuelSummaryResponse.fromMap(
    Map<String, dynamic> map,
    List<int> requestedDeviceIds,
    Map<int, String> deviceNames,
  ) {
    final List<FuelVehicleSummary> summariesList = [];
    final dynamic statusRaw = map['status'];
    final bool status = statusRaw == 1 || statusRaw == true || statusRaw == '1' || statusRaw == 'success';
    final String message = map['message']?.toString() ?? '';

    final dynamic data = map['data'];
    if (data is Map) {
      data.forEach((key, value) {
        final int? deviceId = int.tryParse(key.toString());
        if (deviceId != null && value is Map) {
          final String name = deviceNames[deviceId] ?? 'Vehicle $deviceId';
          summariesList.add(
            FuelVehicleSummary.fromMap(value.cast<String, dynamic>(), deviceId, name),
          );
        }
      });
    } else if (data is List) {
      for (final item in data) {
        if (item is Map) {
          final int? deviceId = int.tryParse(item['device_id']?.toString() ?? '');
          if (deviceId != null) {
            final String name = deviceNames[deviceId] ?? item['device_name']?.toString() ?? 'Vehicle $deviceId';
            summariesList.add(
              FuelVehicleSummary.fromMap(item.cast<String, dynamic>(), deviceId, name),
            );
          }
        }
      }
    }

    // Fallback: If API returned successful root report without data nesting
    if (summariesList.isEmpty && status) {
      final double? fuelConsumed = FuelVehicleSummary._parseDouble(map['fuel_consumpted']);
      if (fuelConsumed != null) {
        final int firstId = requestedDeviceIds.isNotEmpty ? requestedDeviceIds.first : 0;
        final String name = deviceNames[firstId] ?? 'Vehicle $firstId';
        summariesList.add(FuelVehicleSummary.fromMap(map, firstId, name));
      }
    }

    return FuelSummaryResponse(
      status: status,
      message: message,
      summaries: summariesList,
    );
  }
}
