import 'dart:developer';
import 'package:intl/intl.dart';
import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/models/playback/playback_route_data.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/api_service.dart';
import 'package:track_master/utils/app_exception.dart';

/// Handles all playback / route-history API calls.
///
/// Rules:
///  - Uses [ApiService] exclusively — never imports Dio directly.
///  - Returns typed models — never raw Maps.
///  - Reads [user_api_hash] from [SharedPreferenceService].
class PlaybackService {
  PlaybackService._();

  static final PlaybackService instance = PlaybackService._();

  /// Fetches GPS route history for [deviceId] on [date] from GPSwox.
  ///
  /// Uses `/get_history` to fetch the raw GPS coordinates.
  Future<PlaybackRouteData> fetchRouteHistory({
    required int deviceId,
    required DateTime date,
  }) async {
    final String? hash = SharedPreferenceService.instance.getApiHash();
    if (hash == null || hash.isEmpty) {
      throw const AppException(
        'Session expired. Please log in again.',
        statusCode: 401,
      );
    }

    final String fromDateStr = DateFormat('yyyy-MM-dd').format(date);
    final String toDateStr = DateFormat('yyyy-MM-dd').format(date);
    const String fromTimeStr = '00:00';
    const String toTimeStr = '23:59';

    log('PlaybackService: fetchRouteHistory starting for deviceId: $deviceId, date: $fromDateStr');

    try {
      log('PlaybackService: Sending getRaw to endpoint ${ApiConstants.getHistoryRoute}');
      final dynamic raw = await ApiService.instance.getRaw(
        ApiConstants.getHistoryRoute,
        queryParameters: <String, dynamic>{
          'lang': 'en',
          'user_api_hash': hash,
          'device_id': deviceId.toString(),
          'from_date': fromDateStr,
          'from_time': fromTimeStr,
          'to_date': toDateStr,
          'to_time': toTimeStr,
        },
      );
      log('PlaybackService: Fetch successful, parsing response.');
      if (raw is Map) {
        final result = PlaybackRouteData.fromApiResponse(raw.cast<String, dynamic>());
        log('PlaybackService: Parsed ${result.points.length} points and ${result.segments.length} segments.');
        return result;
      } else {
        log('PlaybackService: Response was not a Map.');
        return PlaybackRouteData.empty;
      }
    } catch (e) {
      log('PlaybackService fetch failed: $e');
      rethrow;
    }
  }
}
