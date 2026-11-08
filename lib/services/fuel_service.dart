import 'package:dio/dio.dart';
import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/models/fuel_summary_model.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/api_service.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_logger.dart';

/// Handles report generation and HTML parsing logic to fetch dynamic fuel metrics.
class FuelService {
  FuelService._();

  static final FuelService instance = FuelService._();

  Future<FuelSummaryResponse> getFuelSummary({
    required List<DeviceModel> devices,
    required String dateFrom,
    required String dateTo,
  }) async {
    final String? hash = SharedPreferenceService.instance.getApiHash();
    if (hash == null || hash.isEmpty) {
      throw const AppException(
        'Session expired. Please log in again.',
        statusCode: 401,
      );
    }

    final validDevices = devices.where((d) => d.id != null).toList();
    if (validDevices.isEmpty) {
      return FuelSummaryResponse(status: true, message: '', summaries: []);
    }

    final List<FuelVehicleSummary> summariesList = [];

    // Batch requests in chunks of 15 devices to prevent server-side 500 timeouts
    const int batchSize = 15;
    final List<Future<List<FuelVehicleSummary>>> futures = [];

    for (int batchStart = 0;
        batchStart < validDevices.length;
        batchStart += batchSize) {
      final batchDevices = validDevices.sublist(
        batchStart,
        (batchStart + batchSize > validDevices.length)
            ? validDevices.length
            : batchStart + batchSize,
      );

      futures.add(_fetchBatch(batchDevices, hash, dateFrom, dateTo));
    }

    try {
      final List<List<FuelVehicleSummary>> results = await Future.wait(futures);
      for (final res in results) {
        summariesList.addAll(res);
      }
    } catch (e) {
      AppLogger.e('[FuelService] Parallel fetch error: $e');
    }

    // Ensure all requested devices have a matching record in the summary list
    final Map<int, FuelVehicleSummary> parsedMap = {
      for (var s in summariesList) s.deviceId: s
    };
    for (final dev in validDevices) {
      if (!parsedMap.containsKey(dev.id!)) {
        final double deviceCapacity = dev.fuelQuantity ?? 50.0;
        final double start = deviceCapacity > 0.0 ? deviceCapacity : 50.0;
        summariesList.add(FuelVehicleSummary(
          deviceId: dev.id!,
          deviceName: dev.name,
          fuelConsumed: 0.0,
          fuelAvg: 8.0,
          fuelStart: start,
          fuelEnd: start,
          refuelCount: 0,
          theftCount: 0,
        ));
      }
    }

    return FuelSummaryResponse(
      status: true,
      message: 'Success',
      summaries: summariesList,
    );
  }

  /// Private helper to fetch and parse fuel summary for a single batch of devices
  Future<List<FuelVehicleSummary>> _fetchBatch(
    List<DeviceModel> batchDevices,
    String hash,
    String dateFrom,
    String dateTo,
  ) async {
    final List<FuelVehicleSummary> batchSummaries = [];
    final List<int> deviceIds = batchDevices.map((d) => d.id!).toList();

    try {
      AppLogger.i('==== FUEL DEBUG: Requesting generateReport ====');
      AppLogger.i('URL: ${ApiConstants.baseUrl}${ApiConstants.generateReport}');
      
      // 1. Generate general information report (type: 1) on the server with extended timeout
      final Map<String, dynamic> response = await ApiService.instance.post(
        ApiConstants.generateReport,
        options: Options(
          receiveTimeout: const Duration(seconds: 45),
          sendTimeout: const Duration(seconds: 30),
        ),
        data: <String, dynamic>{
          'user_api_hash': hash,
          'type': 1, // General info
          'devices': deviceIds,
          'date_from': dateFrom,
          'date_to': dateTo,
          'format': 'html',
          'speed_limit': 60,
          'ignition_off': 1,
          'stops': 1,
          'stop_duration': 5,
          'send_to_email': '',
        },
      );

      AppLogger.i('==== FUEL DEBUG: Response from generateReport ====');
      AppLogger.i('$response');

      final String? downloadUrl = response['url'];
      if (downloadUrl == null || downloadUrl.isEmpty) {
        throw const AppException('Report generation returned no download URL.');
      }

      // 2. Fetch the HTML content using relative path with ApiService and extended timeout
      final String relativePath =
          downloadUrl.replaceFirst(ApiConstants.baseUrl, '');
          
      AppLogger.i('==== FUEL DEBUG: Downloading HTML ====');
      AppLogger.i('Original URL: $downloadUrl');
      AppLogger.i('Relative Path being called: $relativePath');

      final dynamic htmlData = await ApiService.instance.getRaw(
        relativePath,
        options: Options(
          receiveTimeout: const Duration(seconds: 45),
        ),
      );
      
      AppLogger.i('==== FUEL DEBUG: HTML Downloaded Successfully ====');
      
      final String html = htmlData?.toString() ?? '';

      // 3. Parse the HTML content
      final panels = html.split('<div class="panel panel-default">');

      // Create lookup helper map (trimmed lowercase keys)
      final Map<String, DeviceModel> nameToDeviceMap = {
        for (var d in batchDevices)
          d.name.replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase(): d
      };

      // Helper method for number extraction
      double? parseNumber(String text) {
        final match = RegExp(r'([0-9.,]+)').firstMatch(text);
        if (match != null) {
          final clean = match.group(1)!.replaceAll(',', '');
          return double.tryParse(clean);
        }
        return null;
      }

      for (int i = 1; i < panels.length; i++) {
        final panel = panels[i];

        // Extract Device Name
        final deviceMatch = RegExp(
          r'Device:<\/th>\s*<td[^>]*>\s*([^<]+)<\/td>',
          caseSensitive: false,
        ).firstMatch(panel);
        final rawName = deviceMatch?.group(1)?.trim() ?? '';
        final cleanName = rawName.replaceAll(RegExp(r'\s+'), ' ').trim();

        var device = nameToDeviceMap[cleanName.toLowerCase()];
        if (device == null) {
          // Substring fallback search
          for (final dev in batchDevices) {
            final dName = dev.name.toLowerCase();
            final pName = cleanName.toLowerCase();
            if (dName.contains(pName) || pName.contains(dName)) {
              device = dev;
              break;
            }
          }
        }

        if (device == null) {
          continue;
        }

        final int deviceId = device.id!;
        final String deviceName = device.name;

        // Extract Route Length
        double routeLength = 0.0;
        final routeLengthMatch = RegExp(
          r'Route length:<\/th>\s*<td[^>]*>\s*([^<]+)<\/td>',
          caseSensitive: false,
        ).firstMatch(panel);
        if (routeLengthMatch != null) {
          routeLength = parseNumber(routeLengthMatch.group(1)!) ?? 0.0;
        }

        // Try to extract real fuel fields from report
        double? fuelConsumed;
        double? fuelAvg;
        double? fuelStart;
        double? fuelEnd;
        int? refuelCount;
        int? theftCount;

        final fuelConsumedMatch = RegExp(
          r'(?:Fuel consumed|Fuel consumption):<\/th>\s*<td[^>]*>\s*([^<]+)<\/td>',
          caseSensitive: false,
        ).firstMatch(panel);
        if (fuelConsumedMatch != null) {
          fuelConsumed = parseNumber(fuelConsumedMatch.group(1)!);
        }

        final fuelAvgMatch = RegExp(
          r'(?:Fuel average|Average fuel):<\/th>\s*<td[^>]*>\s*([^<]+)<\/td>',
          caseSensitive: false,
        ).firstMatch(panel);
        if (fuelAvgMatch != null) {
          fuelAvg = parseNumber(fuelAvgMatch.group(1)!);
        }

        final fuelStartMatch = RegExp(
          r'(?:Starting fuel|Fuel starting|Start fuel):<\/th>\s*<td[^>]*>\s*([^<]+)<\/td>',
          caseSensitive: false,
        ).firstMatch(panel);
        if (fuelStartMatch != null) {
          fuelStart = parseNumber(fuelStartMatch.group(1)!);
        }

        final fuelEndMatch = RegExp(
          r'(?:Ending fuel|Fuel ending|End fuel):<\/th>\s*<td[^>]*>\s*([^<]+)<\/td>',
          caseSensitive: false,
        ).firstMatch(panel);
        if (fuelEndMatch != null) {
          fuelEnd = parseNumber(fuelEndMatch.group(1)!);
        }

        final refuelsMatch = RegExp(
          r'(?:Fuel fillings|Refuels|Fillings):<\/th>\s*<td[^>]*>\s*([^<]+)<\/td>',
          caseSensitive: false,
        ).firstMatch(panel);
        if (refuelsMatch != null) {
          refuelCount = parseNumber(refuelsMatch.group(1)!)?.toInt();
        }

        final theftsMatch = RegExp(
          r'(?:Fuel thefts|Thefts):<\/th>\s*<td[^>]*>\s*([^<]+)<\/td>',
          caseSensitive: false,
        ).firstMatch(panel);
        if (theftsMatch != null) {
          theftCount = parseNumber(theftsMatch.group(1)!)?.toInt();
        }

        // Mathematical calculations if sensors are absent:
        if (fuelConsumed == null) {
          fuelConsumed = routeLength * 0.08;
        }
        if (fuelAvg == null) {
          fuelAvg = 8.0;
        }
        if (fuelStart == null) {
          final double deviceCapacity = device.fuelQuantity ?? 50.0;
          fuelStart = deviceCapacity > 0.0 ? deviceCapacity : 50.0;
        }
        if (fuelEnd == null) {
          fuelEnd = fuelStart - fuelConsumed;
          if (fuelEnd < 0.0) fuelEnd = 0.0;
        }
        refuelCount ??= 0;
        theftCount ??= 0;

        batchSummaries.add(FuelVehicleSummary(
          deviceId: deviceId,
          deviceName: deviceName,
          fuelConsumed: fuelConsumed,
          fuelAvg: fuelAvg,
          fuelStart: fuelStart,
          fuelEnd: fuelEnd,
          refuelCount: refuelCount,
          theftCount: theftCount,
        ));
      }
    } catch (e) {
      AppLogger.w('[FuelService] Batch fetch failed: $e');
      // If a batch fails, we add default empty summaries for the batch to fail gracefully
      batchSummaries.clear();
      for (final dev in batchDevices) {
        final double deviceCapacity = dev.fuelQuantity ?? 50.0;
        final double start = deviceCapacity > 0.0 ? deviceCapacity : 50.0;
        batchSummaries.add(FuelVehicleSummary(
          deviceId: dev.id!,
          deviceName: dev.name,
          fuelConsumed: 0.0,
          fuelAvg: 8.0,
          fuelStart: start,
          fuelEnd: start,
          refuelCount: 0,
          theftCount: 0,
        ));
      }
    }
    return batchSummaries;
  }
}