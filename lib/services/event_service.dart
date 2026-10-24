import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/models/event_model.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/api_service.dart';
import 'package:track_master/utils/app_exception.dart';

/// Handles all event/alert related API calls.
class EventService {
  EventService._();

  static final EventService instance = EventService._();

  /// GET [ApiConstants.getEvents]
  ///
  /// Returns a list of [EventModel] on success.
  /// Throws [AppException] on failure.
  Future<List<EventModel>> getEvents() async {
    final String? hash = SharedPreferenceService.instance.getApiHash();

    if (hash == null || hash.isEmpty) {
      throw const AppException(
        'Session expired. Please log in again.',
        statusCode: 401,
      );
    }

    final dynamic raw = await ApiService.instance.getRaw(
      ApiConstants.getEvents,
      queryParameters: <String, dynamic>{
        'lang': 'en',
        'user_api_hash': hash,
      },
    );

    final List<EventModel> events = [];

    if (raw is Map) {
      final dynamic items = raw['items'];
      if (items is Map) {
        final dynamic data = items['data'];
        if (data is List) {
          for (final dynamic item in data) {
            if (item is Map) {
              events.add(EventModel.fromMap(item.cast<String, dynamic>()));
            }
          }
        }
      }
    }

    return events;
  }
}
