import 'package:dio/dio.dart';
import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/models/complaint/complaint_model.dart';
import 'package:track_master/utils/app_logger.dart';

/// Handles complaint submission to a Google Sheet via Apps Script web app.
class ComplaintService {
  ComplaintService._();

  static final ComplaintService instance =
      ComplaintService._();

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout:
          const Duration(seconds: 15),
      receiveTimeout:
          const Duration(seconds: 15),
      sendTimeout:
          const Duration(seconds: 15),
    ),
  );

  /// Submits complaint data to the Google Apps Script endpoint that writes to the Sheet.
  Future<void> submitComplaint(
    ComplaintModel complaint,
  ) async {
    final String url =
        ApiConstants.googleSheetScriptUrl;

    final Map<String, dynamic> payload = {
      'clientName': complaint.clientName,
      'mobileNumber': complaint.mobileNumber,
      'vehicleNumber': complaint.vehicleNumber,
      'complaintType': complaint.complaintType,
      'complaintDetails': complaint.complaintDetails,
      'city': complaint.city,
      'priority': complaint.priority,
      'clientEmailAddress': complaint.clientEmailAddress,
    };

    try {
      AppLogger.i(
        '[ComplaintService] '
        'Submitting complaint to Google Sheet bridge.',
      );

      AppLogger.i(
        '[ComplaintService] '
        'Request payload: $payload',
      );

      final Response response =
          await _dio.post(
        url,
        data: payload,
        options: Options(
          contentType:
              Headers.jsonContentType,
          responseType:
              ResponseType.json,
          validateStatus: (status) => true,
          followRedirects: true,
          maxRedirects: 5,
        ),
      );

      AppLogger.i(
        '[ComplaintService] '
        'HTTP status: ${response.statusCode}',
      );

      AppLogger.i(
        '[ComplaintService] '
        'Final URL: ${response.realUri}',
      );

      AppLogger.i(
        '[ComplaintService] '
        'Response body: ${response.data}',
      );

      if (response.statusCode == 401 ||
          response.statusCode == 403) {
        AppLogger.e(
          '[ComplaintService] '
          'Google Apps Script rejected the request.',
        );

        throw Exception(
          'The Google Sheet bridge is not public or is blocking requests. '
          'Publish the Apps Script as "Anyone" or update ApiConstants.googleSheetScriptUrl with your deployed script URL.',
        );
      }

      if (response.statusCode != 200 && response.statusCode != 201) {
        final String responseBody =
            response.data?.toString() ?? '';

        AppLogger.e(
          '[ComplaintService] '
          'Sheet bridge returned HTTP '
          '${response.statusCode}.',
        );

        AppLogger.e(
          '[ComplaintService] '
          'Response body: '
          '${responseBody.length > 1000 ? responseBody.substring(0, 1000) : responseBody}',
        );

        throw Exception(
          'Sheet bridge returned HTTP '
          '${response.statusCode}.',
        );
      }

      AppLogger.i(
        '[ComplaintService] '
        'Complaint submitted successfully to Sheet bridge.',
      );
    } on DioException catch (e, stackTrace) {
      AppLogger.e(
        '[ComplaintService] '
        'DioException occurred.',
        error: e,
      );

      AppLogger.e(
        '[ComplaintService] '
        'Dio type: ${e.type}',
      );

      AppLogger.e(
        '[ComplaintService] '
        'Dio message: ${e.message}',
      );

      AppLogger.e(
        '[ComplaintService] '
        'Dio error: ${e.error}',
      );

      AppLogger.e(
        '[ComplaintService] '
        'Dio response: ${e.response?.data}',
      );

      AppLogger.e(
        '[ComplaintService] '
        'Stack trace: $stackTrace',
      );

      throw Exception(
        'Network error: '
        '${e.message ?? 'Unable to reach the Google Sheet bridge.'}',
      );
    } catch (e, stackTrace) {
      AppLogger.e(
        '[ComplaintService] '
        'Submission error: $e',
        error: e,
      );

      AppLogger.e(
        '[ComplaintService] '
        'Stack trace: $stackTrace',
      );

      throw Exception(
        e.toString(),
      );
    }
  }
}