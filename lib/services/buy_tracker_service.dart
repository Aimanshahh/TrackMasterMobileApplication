import 'package:dio/dio.dart';
import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/models/buy_tracker/buy_tracker_model.dart';
import 'package:track_master/utils/app_logger.dart';

/// Handles background HTTP submission of tracker purchase request to the Google Sheet bridge.
class BuyTrackerService {
  BuyTrackerService._();

  static final BuyTrackerService instance = BuyTrackerService._();

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  /// Submits the tracker purchase request to the Google Apps Script endpoint that writes to the Sheet.
  Future<void> submitBuyTracker(BuyTrackerModel query) async {
    final String url =
        ApiConstants.googleSheetScriptUrl;

    final Map<String, dynamic> payload = {
      'clientName': query.clientName,
      'mobileNumber': query.mobileNumber,
      'city': query.city,
      'vehicleType': query.vehicleType,
      'numberOfVehicles': query.numberOfVehicles,
      'needInstallation': query.needInstallation,
      'clientEmailAddress': query.clientEmailAddress,
      'instructionIfAny': query.instructionIfAny,
    };

    try {
      AppLogger.i('Submitting buy tracker form to Google Sheet bridge: $payload');
      final Response response = await _dio.post(
        url,
        data: payload,
        options: Options(
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
          validateStatus: (status) => true,
        ),
      );

      if (response.statusCode == 401 || response.statusCode == 403) {
        AppLogger.e(
            'Google Sheet bridge rejected the tracker request because the script is not publicly accessible.');
        throw Exception(
            'The Google Sheet bridge is not public or is blocking requests. Publish the Apps Script as "Anyone" or update ApiConstants.googleSheetScriptUrl with your deployed script URL.');
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        AppLogger.i('Buy tracker query submitted successfully.');
      } else {
        AppLogger.e(
            'Google Sheet bridge returned non-200 status: ${response.statusCode}');
        throw Exception('Server returned status code ${response.statusCode}');
      }
    } on DioException catch (e) {
      AppLogger.e('Dio error submitting buy tracker query: ${e.message}',
          error: e);
      final String errorMsg = e.message ?? 'Unknown network error';
      throw Exception('Failed to submit: $errorMsg');
    } catch (e) {
      AppLogger.e('Unexpected error submitting buy tracker query: $e',
          error: e);
      throw Exception('An unexpected error occurred during submission.');
    }
  }
}
