import 'dart:async';
import 'dart:developer';
import 'dart:math' as math;
import 'dart:ui';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/event_notification_tracker.dart';
import 'package:track_master/services/parking_guard_service.dart';
import 'package:track_master/services/vehicle_service.dart';

@pragma('vm:entry-point')
class BackgroundServiceManager {
  BackgroundServiceManager._();

  // ============================================================
  // EXISTING EVENT SERVICE
  // ============================================================

  static const String _apiBaseUrl = 'http://45.85.147.132/api';

  static const String _foregroundChannelId = 'vehicle_service_foreground';

  static const String _vehicleEventsChannelId = 'vehicle_events_channel';

  /// How often the background isolate asks the server for new events.
  static const Duration eventPollInterval = Duration(seconds: 15);

  /// Event banners use ids in this range so they can never collide with the
  /// foreground-service notification (888) or the parking guard (99001).
  static const int _eventNotificationIdBase = 1000000;

  /// Persisted marker that this account has already delivered its first
  /// notification-capable poll. Without it, a restart treats every event that
  /// arrived while the service was dead as history and drops it.
  static const String _keyEventsNotifyInitialized = 'events_notify_initialized';

  /// Upper bound on banners per poll cycle; the newest events are shown and
  /// the rest stay marked as seen so a long outage cannot flood the tray.
  static const int _maxNotificationsPerCycle = 10;

  // ============================================================
  // PARKING GUARD
  // ============================================================

  static const String parkingGuardActiveKey = 'parking_guard_active';

  static const String parkingGuardDeviceIdKey = 'parking_guard_device_id';

  static const String parkingGuardLatKey = 'parking_guard_lat';

  static const String parkingGuardLngKey = 'parking_guard_lng';

  static const String parkingGuardVehicleNameKey = 'parking_guard_vehicle_name';

  static const String parkingGuardBreachedKey = 'parking_guard_breached';

  static const String parkingGuardNotificationIdKey =
      'parking_guard_notification_id';

  static const int parkingGuardNotificationId = 99001;

  static const double parkingGuardRadiusMeters = 100.0;

  // Parking Guard is checked much more frequently than normal events.
  static const Duration parkingGuardInterval = Duration(seconds: 5);

  // ============================================================
  // SPEECH QUEUE (background isolate only)
  // ============================================================

  static Future<void> _speechChain = Future<void>.value();

  static void _enqueueSpeech(FlutterTts tts, String text) {
    _speechChain = _speechChain.then((_) async {
      try {
        await tts.speak(text);
      } catch (e) {
        log('[BackgroundService] TTS failed: $e');
      }
    });
  }

  // ============================================================
  // INITIALIZATION
  // ============================================================

  static Future<void> initialize() async {
    final FlutterBackgroundService service = FlutterBackgroundService();

    const AndroidNotificationChannel foregroundChannel =
        AndroidNotificationChannel(
      _foregroundChannelId,
      'TrackMaster Background Monitor',
      description:
          'Keeps TrackMaster monitoring vehicle alerts in the background.',
      importance: Importance.low,
    );

    const AndroidNotificationChannel alertsChannel = AndroidNotificationChannel(
      _vehicleEventsChannelId,
      'Vehicle Alerts',
      description: 'Real-time vehicle alert notifications',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      showBadge: true,
    );

    const AndroidNotificationChannel parkingGuardChannel =
        AndroidNotificationChannel(
      'parking_guard_alarm',
      'Parking Guard Alarm',
      description: 'Urgent alarm when a vehicle leaves its parking zone.',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      showBadge: true,
    );

    final FlutterLocalNotificationsPlugin notifications =
        FlutterLocalNotificationsPlugin();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidSettings,
    );

    await notifications.initialize(initializationSettings);

    final AndroidFlutterLocalNotificationsPlugin? androidNotifications =
        notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidNotifications?.createNotificationChannel(foregroundChannel);

    await androidNotifications?.createNotificationChannel(alertsChannel);

    await androidNotifications?.createNotificationChannel(parkingGuardChannel);

    // Android 8+ takes the sound from the CHANNEL, and an existing
    // channel's sound can never be changed, so the custom alarm sound
    // needs its own channel id. The old channel is left untouched.
    //
    // The channel creation is wrapped so that a missing sound resource
    // (android/app/src/main/res/raw/parking_breach.*) can never stop the
    // background service from being configured.
    try {
      const AndroidNotificationChannel parkingGuardAlarmV2Channel =
          AndroidNotificationChannel(
        'parking_guard_alarm_v2',
        'Parking Guard Alarm',
        description: 'Urgent alarm when a vehicle leaves its parking zone.',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('parking_breach'),
        enableVibration: true,
        showBadge: true,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      );

      await androidNotifications
          ?.createNotificationChannel(parkingGuardAlarmV2Channel);
    } catch (e) {
      log('[BackgroundService] Alarm v2 channel creation failed: $e');
    }

    await androidNotifications?.requestNotificationsPermission();

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,

        // Keep the service alive after the application UI is closed.
        autoStart: true,

        isForegroundMode: true,

        notificationChannelId: _foregroundChannelId,

        initialNotificationTitle: 'TrackMaster Active',

        initialNotificationContent: 'Monitoring vehicles in background...',

        foregroundServiceNotificationId: 888,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: true,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );

    log('[BackgroundService] Initialized.');
  }

  // ============================================================
  // START
  // ============================================================

  static Future<void> start() async {
    final FlutterBackgroundService service = FlutterBackgroundService();

    if (!await service.isRunning()) {
      await service.startService();

      log('[BackgroundService] Service started successfully.');
    } else {
      log('[BackgroundService] Service already running.');
    }
  }

  // ============================================================
  // STOP
  // ============================================================

  static Future<void> stop() async {
    final FlutterBackgroundService service = FlutterBackgroundService();

    if (await service.isRunning()) {
      service.invoke('stopService');

      log('[BackgroundService] Stop requested.');
    }
  }

  // ============================================================
  // IOS
  // ============================================================

  @pragma('vm:entry-point')
  static Future<bool> onIosBackground(ServiceInstance service) async {
    return true;
  }

  // ============================================================
  // BACKGROUND ISOLATE
  // ============================================================

  @pragma('vm:entry-point')
  static void onStart(ServiceInstance service) async {
    WidgetsFlutterBinding.ensureInitialized();

    DartPluginRegistrant.ensureInitialized();

    // Shared preferences gateway for this isolate (parking guard store).
    await SharedPreferenceService.instance.init();

    log('[BackgroundService] Background isolate started.');

    // ----------------------------------------------------------
    // STOP SERVICE
    // ----------------------------------------------------------

    service.on('stopService').listen((event) {
      log('[BackgroundService] Stop command received.');

      service.stopSelf();
    });

    // ----------------------------------------------------------
    // NOTIFICATIONS
    // ----------------------------------------------------------

    final FlutterLocalNotificationsPlugin localNotificationsPlugin =
        FlutterLocalNotificationsPlugin();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await localNotificationsPlugin.initialize(initializationSettings);

    // ----------------------------------------------------------
    // TTS (existing vehicle event system only; Parking Guard uses none)
    // ----------------------------------------------------------

    final FlutterTts tts = FlutterTts();

    try {
      await tts.setEngine('com.google.android.tts');
    } catch (_) {}

    try {
      await tts.setLanguage('en-US');
      await tts.setPitch(1.0);
      await tts.setSpeechRate(0.5);
      await tts.setVolume(1.0);
      await tts.awaitSpeakCompletion(true);
    } catch (_) {}

    // ----------------------------------------------------------
    // DIO
    // ----------------------------------------------------------

    final Dio dio = Dio();

    // ----------------------------------------------------------
    // SHARED PREFERENCES
    // ----------------------------------------------------------

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // ----------------------------------------------------------
    // SETTINGS UPDATE FROM UI
    // ----------------------------------------------------------

    service.on('updateSetting').listen((event) async {
      if (event == null) return;

      final String? key = event['key']?.toString();

      final dynamic value = event['value'];

      if (key == null || value == null) {
        return;
      }

      final SharedPreferences currentPrefs =
          await SharedPreferences.getInstance();

      if (value is bool) {
        await currentPrefs.setBool(key, value);
      } else if (value is int) {
        await currentPrefs.setInt(key, value);
      } else if (value is double) {
        await currentPrefs.setDouble(key, value);
      } else if (value is String) {
        if (value.toLowerCase() == 'true' || value.toLowerCase() == 'false') {
          await currentPrefs.setBool(key, value.toLowerCase() == 'true');
        } else {
          await currentPrefs.setString(key, value);
        }
      }

      if (key == 'settings_voice_assistance_enabled') {
        final bool disabled = (value is bool && !value) ||
            (value is String && value.toLowerCase() == 'false');

        if (disabled) {
          try {
            await tts.stop();
          } catch (_) {}
        }
      }
    });

    // ============================================================
    // EXISTING EVENT INITIALIZATION
    // ============================================================

    final String? hash = prefs.getString('user_api_hash');

    final String? storedIdsHash = prefs.getString('seen_event_ids_hash');

    final Set<int> seenSet = (storedIdsHash == hash)
        ? (prefs.getStringList('seen_event_ids') ?? [])
            .map((id) => int.tryParse(id))
            .whereType<int>()
            .toSet()
        : <int>{};

    // Has this account ever completed a notification-capable poll? Installs
    // that predate the catch-up logic already have seen ids, so they count as
    // initialized and start delivering missed events immediately.
    final bool notificationsInitialized =
        prefs.getBool(_keyEventsNotifyInitialized) ?? seenSet.isNotEmpty;

    // Seed the baseline ONLY for a brand-new account. Running this on every
    // restart would mark events that arrived while the service was dead as
    // seen, which is exactly what swallowed the catch-up batch.
    if (!notificationsInitialized && hash != null && hash.isNotEmpty) {
      try {
        final List<int> fetchedIds = await _fetchEventIds(dio, hash);

        if (fetchedIds.isNotEmpty) {
          seenSet.addAll(fetchedIds);

          await prefs.setStringList(
            'seen_event_ids',
            seenSet.map((id) => id.toString()).toList(),
          );
          await prefs.setString('seen_event_ids_hash', hash);
        }
      } catch (e) {
        log('[BackgroundService] Initial event sync failed: $e');
      }
    }

    // ============================================================
    // EXISTING VEHICLE EVENT TIMER
    // ============================================================

    // Only a brand-new account seeds silently; an initialized account must
    // deliver anything it missed while the service was dead.
    bool seedNextPoll = !notificationsInitialized;
    bool pollInFlight = false;

    Timer.periodic(eventPollInterval, (timer) async {
      if (pollInFlight) return;
      pollInFlight = true;
      try {
        final bool completed = await _pollVehicleEvents(
          dio,
          localNotificationsPlugin,
          tts,
          seedOnly: seedNextPoll,
        );
        if (completed) {
          seedNextPoll = false;
        }
      } finally {
        pollInFlight = false;
      }
    });

    // ============================================================
    // PARKING GUARD TIMER
    // ============================================================
    //
    // In-flight guard: if one check takes longer than the interval, the next
    // tick is skipped instead of running a second check on stale state.

    bool guardInFlight = false;

    Timer.periodic(parkingGuardInterval, (timer) async {
      if (guardInFlight) return;
      guardInFlight = true;
      try {
        await _checkParkingGuard(localNotificationsPlugin);
      } catch (e) {
        log('[ParkingGuard] Timer tick failed: $e');
      } finally {
        guardInFlight = false;
      }
    });

    log(
      '[BackgroundService] '
      'Vehicle events: ${eventPollInterval.inSeconds}s | Parking Guard: 5s',
    );
  }

  // ============================================================
  // EXISTING VEHICLE EVENTS
  // ============================================================

  static Future<bool> _pollVehicleEvents(
    Dio dio,
    FlutterLocalNotificationsPlugin notifications,
    FlutterTts tts, {
    bool seedOnly = false,
  }) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      await prefs.reload();

      final String? hash = prefs.getString('user_api_hash');

      if (hash == null || hash.isEmpty) {
        return false;
      }

      final bool accountChanged =
          prefs.getString('seen_event_ids_hash') != hash;

      final response = await dio
          .get(
            '$_apiBaseUrl/get_events',
            queryParameters: <String, dynamic>{
              'lang': 'en',
              'user_api_hash': hash,
            },
            options: Options(
              sendTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          )
          .timeout(const Duration(seconds: 15));

      if (response.data is! Map) {
        return false;
      }

      final dynamic items = response.data['items'];

      if (items is! Map) {
        return false;
      }

      final dynamic data = items['data'];

      if (data is! List) {
        return false;
      }

      final List<String> savedList = accountChanged
          ? <String>[]
          : prefs.getStringList('seen_event_ids') ?? [];

      final Set<int> currentSeenSet =
          savedList.map((id) => int.tryParse(id)).whereType<int>().toSet();

      final List<Map<String, dynamic>> newEvents = [];

      for (final dynamic item in data) {
        if (item is! Map) continue;

        final int? id = _parseInt(item['id']);

        if (id != null && !currentSeenSet.contains(id)) {
          newEvents.add(Map<String, dynamic>.from(item));

          currentSeenSet.add(id);

          log(
            '[Events] id=$id server_time=${item['time']} '
            'received=${DateTime.now()}',
          );
        }
      }

      if (newEvents.isNotEmpty) {
        final List<int> seenList = currentSeenSet.toList();

        if (seenList.length > 1000) {
          seenList.removeRange(0, seenList.length - 1000);
        }

        await prefs.setStringList(
          'seen_event_ids',
          seenList.map((id) => id.toString()).toList(),
        );
      }

      await prefs.setString('seen_event_ids_hash', hash);
      await prefs.setBool(_keyEventsNotifyInitialized, true);

      if (seedOnly || accountChanged) {
        log(
          '[BackgroundService] Event bookmark seeded '
          '(seedOnly=$seedOnly, accountChanged=$accountChanged) — '
          'skipping notifications for this cycle.',
        );
        return true;
      }

      if (newEvents.isEmpty) {
        return true;
      }

      final bool notificationsEnabled = _getBoolSetting(
        prefs,
        'settings_notifications_enabled',
        true,
      );

      final bool voiceEnabled = _getBoolSetting(
        prefs,
        'settings_voice_assistance_enabled',
        true,
      );

      if (!notificationsEnabled) {
        return true;
      }

      const NotificationDetails notificationDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          _vehicleEventsChannelId,
          'Vehicle Alerts',
          channelDescription: 'Real-time vehicle alert notifications',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          fullScreenIntent: false,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      final Iterable<Map<String, dynamic>> toNotify =
          newEvents.reversed.take(_maxNotificationsPerCycle);

      if (newEvents.length > _maxNotificationsPerCycle) {
        log(
          '[BackgroundService] Catch-up backlog ${newEvents.length} — '
          'showing newest $_maxNotificationsPerCycle, marking the rest seen.',
        );
      }

      for (final event in toNotify) {
        final String title =
            event['device_name']?.toString() ?? 'Vehicle Alert';

        final String message =
            event['message']?.toString() ?? 'New alert received';

        final int? eventId = _parseInt(event['id']);

        // FCM may have delivered this event already; show it exactly once.
        if (eventId != null && !await EventNotificationTracker.claim(eventId)) {
          log('[BackgroundService] Event $eventId already notified — skip.');
          continue;
        }

        final int notificationId =
            _eventNotificationIdBase + ((eventId ?? 0) % 1000000000);

        try {
          await notifications.show(
            notificationId,
            title,
            message,
            notificationDetails,
          );
        } catch (e) {
          if (eventId != null) {
            await EventNotificationTracker.release(eventId);
          }
          log('[BackgroundService] Failed to show banner: $e');
        }

        if (voiceEnabled) {
          final String speakText =
              event['device_name'] != null ? '$title. $message' : message;

          _enqueueSpeech(tts, speakText);
        }
      }

      return true;
    } catch (e, stack) {
      log('[BackgroundService] Vehicle event polling failed: $e');

      log('[BackgroundService] Stack: $stack');

      return false;
    }
  }

  // ============================================================
  // PARKING GUARD CHECK (per vehicle)
  // ============================================================

  /// One notification id per vehicle (99001 + deviceId) so two simultaneous
  /// breaches never overwrite each other.
  static int parkingGuardNotificationIdFor(int deviceId) =>
      parkingGuardNotificationId + deviceId;

  static Future<void> _checkParkingGuard(
    FlutterLocalNotificationsPlugin notifications,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.reload();

      Map<String, dynamic> store =
          SharedPreferenceService.decodeParkingGuardStore(
        prefs.getString(SharedPreferenceService.keyParkingGuardZones),
      );

      // One-time migration of the legacy single-vehicle keys.
      store = await _migrateLegacyGuard(prefs, store, notifications);

      final Map<String, dynamic> zones = store['zones'] as Map<String, dynamic>;
      final Map<String, dynamic> pending =
          store['pendingDelete'] as Map<String, dynamic>;

      // No guarded vehicle => no network work at all.
      if (zones.isEmpty && pending.isEmpty) {
        return;
      }

      // What this run wants to change. Applied onto a FRESH copy of the store
      // at the end, so a Dismiss / Engine Kill / activation done by the user
      // while we were waiting for the network is never overwritten.
      final Set<String> retriedPendingKeys = <String>{};
      final Map<String, Map<String, dynamic>> zoneUpdates =
          <String, Map<String, dynamic>>{};
      final Map<String, String> breachNames = <String, String>{};

      // Retry failed deletes first (idempotent, never raises the alarm).
      for (final String key in pending.keys.toList()) {
        final int? deviceId = _parseInt(key);
        if (deviceId == null) {
          retriedPendingKeys.add(key);
          continue;
        }
        try {
          await ParkingGuardService.instance.deactivateParkingGuard(
            deviceId: deviceId,
          );
          retriedPendingKeys.add(key);
          log('[ParkingGuard] Pending delete retried: device=$deviceId.');
        } catch (e) {
          log('[ParkingGuard] Pending delete retry failed: $e');
        }
      }

      if (zones.isNotEmpty) {
        List<DeviceModel> devices = <DeviceModel>[];
        try {
          devices = await VehicleService.instance.getDevices();
        } catch (e) {
          log('[ParkingGuard] getDevices failed in background isolate: $e');
        }

        if (devices.isEmpty) {
          log('[ParkingGuard] No devices returned — skipping distance check.');
        }

        for (final String key in zones.keys.toList()) {
          if (devices.isEmpty) break;

          final int? deviceId = _parseInt(key);
          final dynamic raw = zones[key];
          if (deviceId == null || raw is! Map) continue;

          DeviceModel? device;
          for (final DeviceModel d in devices) {
            if (d.id == deviceId) {
              device = d;
              break;
            }
          }
          if (device == null) continue;

          final double? lat = device.deviceData?.lat;
          final double? lng = device.deviceData?.lng;
          if (lat == null || lng == null) continue;
          if (lat == 0.0 && lng == 0.0) continue;

          final double radius =
              _parseDouble(raw['radius']) ?? parkingGuardRadiusMeters;
          final double distance = _distanceMeters(
            _parseDouble(raw['lat']) ?? 0.0,
            _parseDouble(raw['lng']) ?? 0.0,
            lat,
            lng,
          );

          final bool alreadyBreached = raw['breached'] == true;
          final int previousOutside = _parseInt(raw['outsideCount']) ?? 0;

          if (distance > radius) {
            // Two consecutive readings outside the zone count as exited.
            final int outside = previousOutside + 1;

            final Map<String, dynamic> update = <String, dynamic>{
              'outsideCount': outside,
            };

            if (outside >= 2 && !alreadyBreached) {
              update['breached'] = true;
              update['awaitingDecision'] = true;
              breachNames[key] = raw['name']?.toString() ?? 'Your vehicle';

              log(
                '[ParkingGuard] BREACH device=$deviceId '
                'distance=${distance.toStringAsFixed(1)}m '
                '— waiting for the user decision.',
              );
            }

            zoneUpdates[key] = update;
          } else if (previousOutside != 0) {
            zoneUpdates[key] = <String, dynamic>{'outsideCount': 0};
          }
          // A vehicle awaiting a decision stays that way until the user
          // answers — returning inside the zone never hides the dialog.
        }
      }

      if (zoneUpdates.isEmpty && retriedPendingKeys.isEmpty) {
        return;
      }

      // ── SAVE FIRST ─────────────────────────────────────────────────────
      // Re-read the store (the user may have changed it while we awaited the
      // network) and merge only what this run is responsible for.
      prefs = await SharedPreferences.getInstance();
      await prefs.reload();

      final Map<String, dynamic> freshStore =
          SharedPreferenceService.decodeParkingGuardStore(
        prefs.getString(SharedPreferenceService.keyParkingGuardZones),
      );
      final Map<String, dynamic> freshZones =
          freshStore['zones'] as Map<String, dynamic>;
      final Map<String, dynamic> freshPending =
          freshStore['pendingDelete'] as Map<String, dynamic>;

      bool changed = false;
      final List<String> toAlarm = <String>[];

      zoneUpdates.forEach((String key, Map<String, dynamic> update) {
        final dynamic target = freshZones[key];
        // Zone removed meanwhile (dismissed / killed / deactivated): skip.
        if (target is! Map<String, dynamic>) return;

        // Never re-raise a breach the user is already answering.
        if (update['breached'] == true && target['breached'] == true) {
          update.remove('breached');
          update.remove('awaitingDecision');
        }

        update.forEach((String field, dynamic value) {
          target[field] = value;
        });
        changed = true;

        if (update['breached'] == true) {
          toAlarm.add(key);
        }
      });

      for (final String key in retriedPendingKeys) {
        if (freshPending.remove(key) != null) {
          changed = true;
        }
      }

      if (changed) {
        await prefs.setString(
          SharedPreferenceService.keyParkingGuardZones,
          SharedPreferenceService.encodeParkingGuardStore(freshStore),
        );
        log('[ParkingGuard] Store saved (breaches: ${toAlarm.length}).');
      }

      // ── THEN ALARM (each one isolated) ─────────────────────────────────
      for (final String key in toAlarm) {
        final int? deviceId = _parseInt(key);
        if (deviceId == null) continue;
        try {
          await _showParkingGuardAlarm(
            notifications,
            deviceId: deviceId,
            vehicleName: breachNames[key] ?? 'Your vehicle',
          );
        } catch (e) {
          // The breach is already saved, so the in-app dialog still appears.
          log('[ParkingGuard] Alarm show failed for device=$deviceId: $e');
        }
      }
    } catch (e, stack) {
      log('[ParkingGuard] Background check failed: $e');
      log('[ParkingGuard] Stack: $stack');
    }
  }

  static Future<void> _showParkingGuardAlarm(
    FlutterLocalNotificationsPlugin notifications, {
    required int deviceId,
    required String vehicleName,
  }) async {
    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'parking_guard_alarm_v2',
      'Parking Guard Alarm',
      channelDescription:
          'Urgent alarm when a vehicle leaves its parking zone.',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      sound: const RawResourceAndroidNotificationSound('parking_breach'),
      ticker: 'PARKING GUARD ALERT',
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
      ongoing: true,
      autoCancel: false,
      // FLAG_INSISTENT: repeat the alarm until the user acts.
      additionalFlags: Int32List.fromList(<int>[4]),
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    const DarwinNotificationDetails darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await notifications.show(
      parkingGuardNotificationIdFor(deviceId),
      '🚨 PARKING GUARD ALERT',
      '$vehicleName has left the 100m parking zone.',
      NotificationDetails(android: androidDetails, iOS: darwinDetails),
    );
  }

  /// Migrates the legacy single-vehicle keys once into the per-vehicle store.
  static Future<Map<String, dynamic>> _migrateLegacyGuard(
    SharedPreferences prefs,
    Map<String, dynamic> store,
    FlutterLocalNotificationsPlugin notifications,
  ) async {
    try {
      final bool active = prefs.getBool(parkingGuardActiveKey) ?? false;
      if (!active) return store;

      final int? deviceId = prefs.getInt(parkingGuardDeviceIdKey);
      final double? lat = prefs.getDouble(parkingGuardLatKey);
      final double? lng = prefs.getDouble(parkingGuardLngKey);
      if (deviceId == null || lat == null || lng == null) return store;

      final bool breached = prefs.getBool(parkingGuardBreachedKey) ?? false;
      final String name =
          prefs.getString(parkingGuardVehicleNameKey) ?? 'Your vehicle';

      (store['zones'] as Map<String, dynamic>)[deviceId.toString()] =
          <String, dynamic>{
        'lat': lat,
        'lng': lng,
        'radius': parkingGuardRadiusMeters,
        'name': name,
        'breached': breached,
        'awaitingDecision': breached,
        'outsideCount': 0,
        'zoneIds': <int>[],
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      };

      await prefs.setString(
        SharedPreferenceService.keyParkingGuardZones,
        SharedPreferenceService.encodeParkingGuardStore(store),
      );

      await prefs.remove(parkingGuardActiveKey);
      await prefs.remove(parkingGuardDeviceIdKey);
      await prefs.remove(parkingGuardLatKey);
      await prefs.remove(parkingGuardLngKey);
      await prefs.remove(parkingGuardVehicleNameKey);
      await prefs.remove(parkingGuardBreachedKey);

      log('[ParkingGuard] Legacy guard migrated: device=$deviceId.');

      // The old fixed notification (99001) belonged to this legacy guard.
      try {
        await notifications.cancel(parkingGuardNotificationId);
        if (breached) {
          await _showParkingGuardAlarm(
            notifications,
            deviceId: deviceId,
            vehicleName: name,
          );
        }
      } catch (e) {
        // State is already saved above; a notification failure is not fatal.
        log('[ParkingGuard] Legacy alarm show failed: $e');
      }
    } catch (e) {
      log('[ParkingGuard] Legacy migration failed: $e');
    }
    return store;
  }

  /// Stops the alarm of ONE vehicle (legacy 99001 when deviceId is null).
  static Future<void> stopParkingGuardAlarm({int? deviceId}) async {
    try {
      final FlutterLocalNotificationsPlugin notifications =
          FlutterLocalNotificationsPlugin();
      await notifications.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );

      if (deviceId != null) {
        await notifications.cancel(
          parkingGuardNotificationIdFor(deviceId),
        );
        log('[ParkingGuard] Alarm stopped for device=$deviceId.');
        return;
      }

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool(parkingGuardBreachedKey, false);
      await notifications.cancel(parkingGuardNotificationId);
      log('[ParkingGuard] Alarm stopped.');
    } catch (e) {
      log('[ParkingGuard] Alarm stop failed: $e');
    }
  }

  /// Clears every Parking Guard key and cancels every alarm notification.
  static Future<void> clearParkingGuard() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.reload();

      final Map<String, dynamic> store =
          SharedPreferenceService.decodeParkingGuardStore(
        prefs.getString(SharedPreferenceService.keyParkingGuardZones),
      );
      final Map<String, dynamic> zones = store['zones'] as Map<String, dynamic>;
      final Map<String, dynamic> pending =
          store['pendingDelete'] as Map<String, dynamic>;

      final FlutterLocalNotificationsPlugin notifications =
          FlutterLocalNotificationsPlugin();
      await notifications.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );

      for (final String key in <String>{...zones.keys, ...pending.keys}) {
        final int? id = _parseInt(key);
        if (id != null) {
          await notifications.cancel(parkingGuardNotificationIdFor(id));
        }
      }
      await notifications.cancel(parkingGuardNotificationId);

      await prefs.remove(SharedPreferenceService.keyParkingGuardZones);
      await prefs.setBool(parkingGuardActiveKey, false);
      await prefs.setBool(parkingGuardBreachedKey, false);
      await prefs.remove(parkingGuardDeviceIdKey);
      await prefs.remove(parkingGuardLatKey);
      await prefs.remove(parkingGuardLngKey);
      await prefs.remove(parkingGuardVehicleNameKey);

      log('[ParkingGuard] Guard completely cleared.');
    } catch (e) {
      log('[ParkingGuard] Clear failed: $e');
    }
  }

  // ============================================================
  // HAVERSINE DISTANCE
  // ============================================================

  static double _distanceMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const double earthRadius = 6371000.0;

    final double dLat = _degToRad(lat2 - lat1);

    final double dLng = _degToRad(lng2 - lng1);

    final double a = (math.sin(dLat / 2) * math.sin(dLat / 2)) +
        math.cos(_degToRad(lat1)) *
            math.cos(_degToRad(lat2)) *
            (math.sin(dLng / 2) * math.sin(dLng / 2));

    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  static double _degToRad(double degrees) {
    return degrees * math.pi / 180.0;
  }

  // ============================================================
  // HELPERS
  // ============================================================

  static double? _parseDouble(dynamic value) {
    if (value is double) {
      return value;
    }

    if (value is int) {
      return value.toDouble();
    }

    if (value is String) {
      return double.tryParse(value.trim());
    }

    return null;
  }

  static int? _parseInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is double) {
      return value.toInt();
    }

    if (value is String) {
      return int.tryParse(value);
    }

    return null;
  }

  static bool _getBoolSetting(
    SharedPreferences prefs,
    String key,
    bool defaultValue,
  ) {
    final dynamic value = prefs.get(key);

    if (value is bool) {
      return value;
    }

    if (value is String) {
      return value.toLowerCase() == 'true';
    }

    return defaultValue;
  }

  // ============================================================
  // FETCH EVENT IDS
  // ============================================================

  static Future<List<int>> _fetchEventIds(Dio dio, String hash) async {
    try {
      final response = await dio.get(
        '$_apiBaseUrl/get_events',
        queryParameters: <String, dynamic>{
          'lang': 'en',
          'user_api_hash': hash,
        },
      );

      final List<int> ids = [];

      if (response.data is Map) {
        final dynamic items = response.data['items'];

        if (items is Map) {
          final dynamic data = items['data'];

          if (data is List) {
            for (final dynamic item in data) {
              if (item is Map) {
                final int? id = _parseInt(item['id']);

                if (id != null) {
                  ids.add(id);
                }
              }
            }
          }
        }
      }

      return ids;
    } catch (_) {
      return [];
    }
  }
}
