import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:track_master/utils/app_logger.dart';
import 'package:track_master/services/api_service.dart';
import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/prefs/shared_preference_service.dart';

/// Service that handles Firebase Cloud Messaging (FCM) integration.
/// Contains no UI, state, or controller logic. Called only by providers.
class FirebaseMessagingService {
  FirebaseMessagingService._();

  static final FirebaseMessagingService instance =
      FirebaseMessagingService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  /// Requests notification permissions.
  Future<NotificationSettings> requestPermission() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      AppLogger.i(
        '[FirebaseMessagingService] Permission status: ${settings.authorizationStatus}',
      );

      return settings;
    } catch (e) {
      AppLogger.e(
        '[FirebaseMessagingService] Error requesting permission: $e',
      );
      rethrow;
    }
  }

  /// Gets the unique registration token for this device.
  Future<String?> getToken() async {
    try {
      final token = await _messaging.getToken();

      AppLogger.i(
        '[FirebaseMessagingService] Device token: $token',
      );

      return token;
    } catch (e) {
      AppLogger.e(
        '[FirebaseMessagingService] Error fetching token: $e',
      );
      return null;
    }
  }

  // ================================================================
  // START: FCM TOKEN REGISTRATION WITH SERVER
  // This sends the device's FCM token to the backend so the server
  // can send push notifications to this specific device.
  // Remove everything between the START and END comments if this
  // functionality is no longer required.
  // ================================================================

  Future<void> registerTokenWithServer(String token) async {
    try {
      final String? hash =
          SharedPreferenceService.instance.getApiHash();

      if (hash == null || hash.isEmpty) return;

      await ApiService.instance.post(
        ApiConstants.updateUserProfile,
        data: {
          'user_api_hash': hash,
          'gcm_id': token,
        },
      );

      AppLogger.i(
        '[FirebaseMessagingService] Token registered with server.',
      );
    } catch (e) {
      AppLogger.e(
        '[FirebaseMessagingService] Failed to register token: $e',
      );
    }
  }

  // ================================================================
  // END: FCM TOKEN REGISTRATION WITH SERVER
  // ================================================================

  /// Stream of messages received while the app is in the foreground.
  Stream<RemoteMessage> get onMessage =>
      FirebaseMessaging.onMessage;

  /// Stream of messages received when the app is opened from a notification.
  Stream<RemoteMessage> get onMessageOpenedApp =>
      FirebaseMessaging.onMessageOpenedApp;

  /// Retrieves the message that caused the app to open from a terminated state.
  Future<RemoteMessage?> getInitialMessage() async {
    try {
      return await _messaging.getInitialMessage();
    } catch (e) {
      AppLogger.e(
        '[FirebaseMessagingService] Error getting initial message: $e',
      );
      return null;
    }
  }
}