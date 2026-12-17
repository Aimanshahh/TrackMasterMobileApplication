import 'package:dio/dio.dart';
import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/models/chat/chat_message_model.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/api_service.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_logger.dart';

/// Talks to the customer support chat endpoints.
/// No UI or state here — called only by [SupportChatProvider].
class SupportChatService {
  SupportChatService._();

  static final SupportChatService instance = SupportChatService._();

  static const String _tag = 'SupportChatService';
  static const int maxMessageLength = 2000;

  String _hash() {
    final String? hash = SharedPreferenceService.instance.getApiHash();
    if (hash == null || hash.isEmpty) {
      throw const AppException(
        'Session expired. Please log in again.',
        statusCode: 401,
      );
    }
    return hash;
  }

  /// GET /v2/customer/chat/thread
  ///
  /// [afterId] = 0 on first load (last ~50 messages), then the previous
  /// `last_id` to receive only new messages.
  Future<ChatThreadResponse> fetchThread({
    required int afterId,
    bool markRead = true,
  }) async {
    final Map<String, dynamic> json = await ApiService.instance.get(
      ApiConstants.chatThread,
      queryParameters: <String, dynamic>{
        'user_api_hash': _hash(),
        'after_id': afterId,
        'mark_read': markRead ? 1 : 0,
      },
    );

    if (json['status'] != 1) {
      throw AppException(
        (json['message'] ?? 'Could not load messages.').toString(),
      );
    }
    return ChatThreadResponse.fromMap(json);
  }

  /// POST /v2/customer/chat/send (form-urlencoded body, hash in query).
  Future<ChatMessageModel> sendMessage(String message) async {
    AppLogger.d('[$_tag] sendMessage()');
    final Map<String, dynamic> json = await ApiService.instance.post(
      ApiConstants.chatSend,
      queryParameters: <String, dynamic>{'user_api_hash': _hash()},
      data: <String, dynamic>{'message': message},
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );

    final dynamic data = json['data'];
    if (json['status'] != 1 || data is! Map) {
      throw AppException(
        (json['message'] ?? 'Message could not be sent.').toString(),
      );
    }
    return ChatMessageModel.fromMap(data.cast<String, dynamic>());
  }
}
