import 'dart:async';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:track_master/models/event_model.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/screens/chat/live_chat/screen.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/event_service.dart';
import 'package:track_master/services/event_notification_tracker.dart';
import 'package:track_master/services/firebase_messaging_service.dart';
import 'package:track_master/utils/app_logger.dart';

/// Provider that manages notifications/alerts UI state,
/// permissions, and service synchronization.
class AlertsProvider extends ChangeNotifier {
  final List<EventModel> _events = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription? _serviceSubscription;

  // Local notifications instance for requesting permission
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // TTS instance for foreground push notifications
  final FlutterTts _tts = FlutterTts();

  AlertsProvider() {
    _initNotificationsAndPermissions();
    _initTts();
    _initFirebaseMessaging();
    _listenBackgroundEvents();
  }

  List<EventModel> get events => _events;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  /// Initializes notifications and requests permission for Android 13+.
  Future<void> _initNotificationsAndPermissions() async {
    try {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
      );

      await _localNotificationsPlugin.initialize(
        initializationSettings,
      );

      // Request permission on Android 13+ (API 33+)
      await _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      AppLogger.i(
        '[AlertsProvider] Local notifications initialized and permissions requested.',
      );
    } catch (e) {
      AppLogger.e(
        '[AlertsProvider] Failed to initialize local notifications: $e',
      );
    }
  }

  /// Listens to events dispatched by the BackgroundService isolate.
  void _listenBackgroundEvents() {
    try {
      _serviceSubscription =
          FlutterBackgroundService().on('onNewEvent').listen((event) {
        AppLogger.i(
          '[AlertsProvider] Received update notification from background service.',
        );

        fetchEvents();
      });
    } catch (e) {
      AppLogger.w(
        '[AlertsProvider] Failed to subscribe to background service: $e',
      );
    }
  }

  /// Refreshes the local events list.
  Future<void> fetchEvents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final List<EventModel> fetched = await EventService.instance.getEvents();

      _events.clear();
      _events.addAll(fetched);
      _errorMessage = null;

      // Keep the "already seen" watermark scoped to the current account.
      // Without this, logging in (especially after a logout) replayed the
      // whole first page of historical alerts as if they were brand new.
      await _syncSeenWatermarkForAccount();
    } catch (e) {
      _errorMessage = e.toString();

      AppLogger.e(
        '[AlertsProvider] Error fetching events: $e',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Deletes a notification from the local list.
  void deleteEvent(int eventId) {
    _events.removeWhere((event) => event.id == eventId);
    notifyListeners();
  }

  Future<void> _initTts() async {
    try {
      try {
        await _tts.setEngine("com.google.android.tts");
      } catch (_) {}

      await _tts.setLanguage("en-US");
      await _tts.setPitch(1.0);
      await _tts.setSpeechRate(0.5);
      await _tts.setVolume(1.0);
      await _tts.awaitSpeakCompletion(true);

      AppLogger.i(
        '[AlertsProvider] TTS initialized successfully.',
      );
    } catch (e) {
      AppLogger.e(
        '[AlertsProvider] Error initializing TTS: $e',
      );
    }
  }

  /// Events with id greater than the last-seen id, newest first.
  List<EventModel> getUnseenEventsSorted() {
    final int lastSeenId =
        SharedPreferenceService.instance.getLastSeenEventId();
    final List<EventModel> unseen =
        _events.where((e) => e.id > lastSeenId).toList();
    unseen.sort((a, b) => b.id.compareTo(a.id));
    return unseen;
  }

  /// Resets the in-app last-seen watermark whenever the signed-in account
  /// changes. On a fresh account the watermark is adopted as the newest
  /// existing event id, so the historical backlog is never replayed — only
  /// genuinely new alerts are shown afterwards.
  Future<void> _syncSeenWatermarkForAccount() async {
    final prefs = SharedPreferenceService.instance;
    final String? hash = prefs.getApiHash();
    if (hash == null || hash.isEmpty) return;
    if (prefs.getLastSeenEventIdHash() == hash) return;

    if (_events.isNotEmpty) {
      final int maxId =
          _events.map((e) => e.id).reduce((a, b) => a > b ? a : b);
      await prefs.saveLastSeenEventId(maxId);
    }
    await prefs.saveLastSeenEventIdHash(hash);

    AppLogger.i(
      '[AlertsProvider] Account changed — alert watermark reset to the '
      'newest existing event.',
    );
  }

  /// Marks every event currently loaded as "seen" so it won't pop up again.
  Future<void> markAllCurrentEventsSeen() async {
    if (_events.isEmpty) return;
    final int maxId = _events.map((e) => e.id).reduce((a, b) => a > b ? a : b);
    await SharedPreferenceService.instance.saveLastSeenEventId(maxId);
  }

  /// Marks only [events] as "seen" (used after the user has actually viewed
  /// the notifications list). Advancing the watermark only to what was shown
  /// means alerts that arrive later are still surfaced next visit.
  Future<void> markEventsSeen(Iterable<EventModel> events) async {
    final List<EventModel> list = events.toList();
    if (list.isEmpty) return;
    final int maxId = list.map((e) => e.id).reduce((a, b) => a > b ? a : b);
    await SharedPreferenceService.instance.saveLastSeenEventId(maxId);
  }

  /// Speaks [text] aloud if voice assistance is enabled in settings.
  Future<void> speakText(String text) async {
    final prefs = SharedPreferenceService.instance;
    await prefs.reload();
    if (!prefs.getVoiceAssistanceEnabled()) return;
    try {
      await _tts.speak(text);
    } catch (e) {
      AppLogger.e('[AlertsProvider] TTS failed: $e');
    }
  }

  /// Initializes FCM listeners and handles token retrieval.
  Future<void> _initFirebaseMessaging() async {
    log('[FCM] Starting _initFirebaseMessaging...');

    try {
      final fcmService = FirebaseMessagingService.instance;

      // Request remote notifications permissions
      log('[FCM] Requesting permissions...');
      await fcmService.requestPermission();
      log('[FCM] Permissions requested.');

      // Retrieve device unique registration token
      log('[FCM] Fetching FCM token...');
      final token = await fcmService.getToken();

      AppLogger.i('[AlertsProvider] Device FCM token: $token');

      // Register this device against the signed-in user so the backend can
      // push to it while the app is backgrounded or terminated. This is a
      // no-op before login; sign-in and splash call it again once the user
      // id is available. Not awaited: the listeners below must attach
      // immediately, and a slow request must not delay them.
      unawaited(fcmService.registerTokenWithServer());

      // A rotated token silently stops delivery until it is re-registered.
      fcmService.listenTokenRefresh();

      // Listen to incoming foreground push notifications
      fcmService.onMessage.listen((RemoteMessage message) async {
        AppLogger.i(
          '[AlertsProvider] Foreground push notification received: '
          '${message.messageId}',
        );

        await _handleForegroundPushNotification(message);
      });

      // Handle user tapping on a notification when the app is in the
      // background.
      fcmService.onMessageOpenedApp.listen((RemoteMessage message) {
        AppLogger.i(
          '[AlertsProvider] App opened from FCM notification click: '
          '${message.messageId}',
        );

        if (message.data['type'] == 'support_chat') {
          Nav.to(const LiveChatScreen());
          return;
        }
        fetchEvents();
      });

      // Handle notification launching application from terminated state.
      final initialMessage = await fcmService.getInitialMessage();

      if (initialMessage != null) {
        AppLogger.i(
          '[AlertsProvider] App launched from terminated state '
          'via notification click',
        );

        if (initialMessage.data['type'] == 'support_chat') {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => Nav.to(const LiveChatScreen()),
          );
          return;
        }
        fetchEvents();
      }
    } catch (e) {
      AppLogger.e(
        '[AlertsProvider] Failed to initialize FCM in provider: $e',
      );
    }
  }

  /// Process foreground push notifications
  /// (display local notification banner + play TTS).
  Future<void> _handleForegroundPushNotification(
    RemoteMessage message,
  ) async {
    final prefs = SharedPreferenceService.instance;

    await prefs.reload();

    final bool notificationsEnabled = prefs.getNotificationsEnabled();

    final bool soundEnabled = prefs.getSoundEnabled();

    final bool vibrateEnabled = prefs.getVibrateEnabled();

    final bool voiceAssistanceEnabled = prefs.getVoiceAssistanceEnabled();

    // If notifications are completely disabled, exit early.
    if (!notificationsEnabled) {
      AppLogger.i(
        '[AlertsProvider] Notifications disabled. '
        'Skipping foreground push display.',
      );

      fetchEvents();
      return;
    }

    final notification = message.notification;
    final data = message.data;

    final String title = notification?.title ??
        data['title']?.toString() ??
        data['device_name']?.toString() ??
        'Vehicle Alert';

    final String body = notification?.body ??
        data['body']?.toString() ??
        data['message']?.toString() ??
        'New alert received';

    // Use the stable pre-registered channel ID.
    const String channelId = 'vehicle_events_channel';

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      channelId,
      'Vehicle Alerts',
      channelDescription: 'Real-time vehicle alert notifications',
      importance: Importance.max,
      priority: Priority.high,
      playSound: soundEnabled,
      enableVibration: vibrateEnabled,
    );

    final DarwinNotificationDetails darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: soundEnabled,
    );

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    final dynamic rawEventId = data['event_id'] ?? data['id'];
    final int? eventId = rawEventId is int
        ? rawEventId
        : int.tryParse(rawEventId?.toString() ?? '');

    // The background poll may already have shown this event.
    if (eventId != null && !await EventNotificationTracker.claim(eventId)) {
      AppLogger.i(
        '[AlertsProvider] Event $eventId already notified — skipping duplicate.',
      );
      fetchEvents();
      return;
    }

    final int notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    try {
      await _localNotificationsPlugin.show(
        notificationId,
        title,
        body,
        notificationDetails,
      );
    } catch (e) {
      if (eventId != null) {
        // Let the poller or a later message retry this alert.
        await EventNotificationTracker.release(eventId);
      }
      AppLogger.e(
        '[AlertsProvider] Failed to display local notification '
        'for push: $e',
      );
    }

    if (voiceAssistanceEnabled) {
      try {
        final String speakText = "$title. $body";

        AppLogger.i(
          '[AlertsProvider] Speaking foreground TTS: $speakText',
        );

        final result = await _tts.speak(speakText);

        AppLogger.i(
          '[AlertsProvider] TTS speak result: $result',
        );
      } catch (e) {
        AppLogger.e(
          '[AlertsProvider] Failed to run TTS for push: $e',
        );
      }
    } else {
      AppLogger.i(
        '[AlertsProvider] TTS voice assistance is disabled in preferences.',
      );
    }

    // Refresh UI alerts.
    fetchEvents();
  }

  @override
  void dispose() {
    _serviceSubscription?.cancel();
    super.dispose();
  }
}
