import 'dart:developer';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/providers/drawer_provider.dart';
import 'package:track_master/providers/fuel_rate_provider.dart';
import 'package:track_master/providers/nav_bar_provider.dart';
import 'package:track_master/providers/profile_provider.dart';
import 'package:track_master/providers/sign_in_provider.dart';
import 'package:track_master/providers/sign_up_provider.dart';
import 'package:track_master/providers/auth_provider.dart';
import 'package:track_master/providers/splash_provider.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/providers/settings_provider.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/providers/commands_provider.dart';
import 'package:track_master/providers/alerts_provider.dart';
import 'package:track_master/providers/report_provider.dart';
import 'package:track_master/providers/fuel_summary_provider.dart';
import 'package:track_master/providers/share_location_provider.dart';
import 'package:track_master/providers/parking_guard_provider.dart';
import 'package:track_master/providers/playback_provider.dart';
import 'package:track_master/providers/alerts_management_provider.dart';
import 'package:track_master/providers/fuel_price_provider.dart';
import 'package:track_master/providers/complaint_provider.dart';
import 'package:track_master/providers/buy_tracker_provider.dart';
import 'package:track_master/screens/splash/screen.dart';
import 'package:track_master/services/background_service_manager.dart';
import 'package:track_master/services/event_notification_tracker.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/themes/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:track_master/config/firebase_options.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Reads the event id used for cross-pipeline deduplication.
int? _parseEventId(dynamic value) {
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

/// Top-level background message handler for FCM notifications.
/// This runs in a SEPARATE DART ISOLATE when the app is closed/backgrounded.
///
/// IMPORTANT CONSTRAINTS for background isolates:
///   1. Must be a top-level function (not a class method).
///   2. @pragma('vm:entry-point') is REQUIRED.
///   3. Firebase MUST be initialized FIRST before any other operation.
///   4. TTS is NOT done here — TTS requires audio focus and an active engine
///      context, which are NOT available in a cold isolate. The persistent
///      BackgroundServiceManager foreground service (if running) handles TTS.
///   5. Keep this function as LEAN as possible — Android will kill the isolate
///      as soon as the Future completes, so long-running operations will be cut off.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  log('[FCM Background] MESSAGE RECEIVED: ${message.messageId}');
  // Step 1: Initialize Flutter bindings (required in background isolate)
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  // Step 2: Initialize Firebase FIRST — everything else depends on it.
  // Guard with apps.isEmpty so a hot-restart or duplicate isolate spawn
  // does not throw [core/duplicate-app].
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform);
    }
  } catch (e) {
    log('[FCM Background] Firebase init error: $e');
  }

  // Step 3: Read user settings from SharedPreferences
  SharedPreferences prefs;
  try {
    prefs = await SharedPreferences.getInstance();
    await prefs.reload();
  } catch (e) {
    log('[FCM Background] SharedPreferences init error: $e');
    return;
  }

  bool getBool(String key, bool def) {
    final val = prefs.get(key);
    if (val is bool) return val;
    if (val is String) return val.toLowerCase() == 'true';
    return def;
  }

  final bool notificationsEnabled =
      getBool('settings_notifications_enabled', true);
  if (!notificationsEnabled) {
    log('[FCM Background] Notifications disabled — skipping.');
    return;
  }

  final bool soundEnabled = getBool('settings_sound_enabled', true);
  final bool vibrateEnabled = getBool('settings_vibrate_enabled', true);

  // The polling fallback may have shown this event already. Claim it here so
  // FCM does not produce a second banner for the same vehicle event.
  final int? eventId =
      _parseEventId(message.data['event_id'] ?? message.data['id']);
  if (eventId != null && !await EventNotificationTracker.claim(eventId)) {
    log('[FCM Background] Event $eventId already notified — skipping.');
    return;
  }

  // Step 4: Extract notification content. The backend may send a
  // `notification` block, a data-only payload, or both, so every common key
  // is read before falling back to generic text.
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

  // Step 5: Show the local notification using the STABLE registered channel ID.
  // Using 'vehicle_events_channel' which is pre-registered in:
  //   - AndroidManifest.xml (default_notification_channel_id meta-data)
  //   - main() via createNotificationChannel()
  //   - BackgroundServiceManager.initialize()
  // A mismatched or dynamic channel ID causes Android to silently drop notifications.
  // If the payload carries a `notification` block, Android has ALREADY put it
  // in the tray before this isolate runs (FlutterFire invokes the background
  // handler after the SDK displays it). Showing it here again is what creates
  // double banners. Data-only messages still need this local display.
  if (message.notification != null) {
    log('[FCM Background] Notification already displayed by the system.');
  } else {
    try {
      final FlutterLocalNotificationsPlugin plugin =
          FlutterLocalNotificationsPlugin();

      const AndroidInitializationSettings androidInit =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      await plugin.initialize(
        const InitializationSettings(android: androidInit),
      );

      // This isolate can be the first code to run after a cold start, so the
      // channel is (re)created here as well. Creation is idempotent.
      await plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              'vehicle_events_channel',
              'Vehicle Alerts',
              description: 'Real-time vehicle alert notifications',
              importance: Importance.max,
              playSound: true,
              enableVibration: true,
            ),
          );

      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'vehicle_events_channel',
        'Vehicle Alerts',
        channelDescription: 'Real-time vehicle alert notifications',
        importance: Importance.max,
        priority: Priority.high,
        playSound: soundEnabled,
        enableVibration: vibrateEnabled,
        fullScreenIntent: false,
        ticker: title,
      );

      // Per-message id so two alerts arriving together are not collapsed into
      // a single tray entry.
      final int notificationId = (message.messageId?.hashCode ??
              DateTime.now().millisecondsSinceEpoch) &
          0x7fffffff;

      await plugin.show(
        notificationId,
        title,
        body,
        NotificationDetails(
          android: androidDetails,
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
      log('[FCM Background] Notification displayed: $title');
    } catch (e) {
      if (eventId != null) {
        // Let the polling fallback retry an event we could not display.
        await EventNotificationTracker.release(eventId);
      }
      log('[FCM Background] Notification show failed: $e');
    }
  }

  // Play background TTS for FCM notifications
  final bool voiceAssistanceEnabled =
      getBool('settings_voice_assistance_enabled', true);
  log('[FCM Background] Voice assistance enabled: $voiceAssistanceEnabled');
  if (voiceAssistanceEnabled) {
    try {
      final FlutterTts tts = FlutterTts();
      try {
        await tts.setEngine("com.google.android.tts");
      } catch (_) {}
      await tts.setLanguage("en-US");
      await tts.setPitch(1.0);
      await tts.setSpeechRate(0.5);
      await tts.setVolume(1.0);
      await tts.awaitSpeakCompletion(true);
      final String speakText = "$title. $body";
      log('[FCM Background] Speaking TTS: $speakText');
      final result = await tts.speak(speakText);
      log('[FCM Background] TTS speak result: $result');
    } catch (e) {
      log('[FCM Background] TTS failed: $e');
    }
  } else {
    log('[FCM Background] TTS voice assistance is disabled in preferences.');
  }
}

/// Creates the notification channel used for background FCM messages.
///
/// Android 8+ silently drops a notification posted to a channel that does not
/// exist, so this must run on every process start regardless of whether
/// Firebase initialization succeeded.
Future<void> _createDefaultNotificationChannel() async {
  try {
    final FlutterLocalNotificationsPlugin localNotificationsPlugin =
        FlutterLocalNotificationsPlugin();
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );
    await localNotificationsPlugin.initialize(initSettings);

    await localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            'vehicle_events_channel',
            'Vehicle Alerts',
            description: 'Real-time vehicle alert notifications',
            importance: Importance.max,
            playSound: true,
            enableVibration: true,
          ),
        );
    log('[FirebaseInit] Default notification channel ready.');
  } catch (e) {
    log('[FirebaseInit] Default notification channel failed: $e');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Register the FCM background handler before ANY await. The plugin stores
  // the callback handle, and a message delivered while the app is cold
  // starting is dropped if registration happens later.
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  log('[FirebaseInit] Initializing Firebase...');
  try {
    // Guard: only initialize if no app is registered yet.
    // Hot-restart / background isolates can leave a stale [DEFAULT] app,
    // causing [core/duplicate-app] on the second call.
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      log('[FirebaseInit] Firebase initialized successfully.');
    } else {
      log('[FirebaseInit] Firebase already initialized — skipping.');
    }
  } catch (e) {
    log('[FirebaseInit] Firebase initialization failed: $e');
  }

  // Independent of Firebase: a missing channel means no visible notification
  // in the background/terminated state, even if the message arrived.
  await _createDefaultNotificationChannel();

  await SharedPreferenceService.instance.init();
  await BackgroundServiceManager.initialize();
  await EasyLocalization.ensureInitialized();

  // Determine start locale from persisted settings
  final String savedLang =
      SharedPreferenceService.instance.getSelectedLanguage();
  final Locale startLocale = _langToLocale(savedLang);

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en'),
        Locale('ur'),
        Locale('ps'),
        Locale('pa'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: startLocale,
      child: const MyApp(),
    ),
  );
}

/// Maps a stored language name to its [Locale].
Locale _langToLocale(String lang) {
  switch (lang.toLowerCase()) {
    case 'urdu':
      return const Locale('ur');
    case 'pashto':
    case 'pushto':
      return const Locale('ps');
    case 'punjabi':
      return const Locale('pa');
    case 'english':
    default:
      return const Locale('en');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    Nav.key = GlobalKey<NavigatorState>();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DrawerProvider()),
        ChangeNotifierProvider(create: (_) => FuelRateProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => SignInProvider()),
        ChangeNotifierProvider(create: (_) => SignUpProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SplashProvider()),
        ChangeNotifierProvider(create: (_) => VehiclesProvider()),
        ChangeNotifierProvider(create: (_) => FuelPriceProvider()),
        ChangeNotifierProvider(create: (_) => NavBarProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => CommandsProvider()),
        ChangeNotifierProvider(
          create: (_) => AlertsProvider(),
          lazy: false,
        ),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
        ChangeNotifierProvider(create: (_) => FuelSummaryProvider()),
        ChangeNotifierProvider(create: (_) => ShareLocationProvider()),
        ChangeNotifierProvider(create: (_) => ParkingGuardProvider()),
        ChangeNotifierProvider(create: (_) => PlaybackProvider()),
        ChangeNotifierProvider(create: (_) => AlertsManagementProvider()),
        ChangeNotifierProvider(create: (_) => ComplaintProvider()),
        ChangeNotifierProvider(create: (_) => BuyTrackerProvider()),
      ],
      child: MaterialApp(
        key: ValueKey(context.locale.toString()),
        navigatorKey: Nav.key,
        color: AppColors.kWhite,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        builder: (context, child) {
          return LayoutBuilder(
            builder: (context, constraints) {
              return OrientationBuilder(
                builder: (context, orientation) {
                  SizeConfig().init(constraints, orientation);
                  return child!;
                },
              );
            },
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}
