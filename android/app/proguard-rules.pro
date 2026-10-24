# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Flutter Background Service
-keep class id.flutter.flutter_background_service.** { *; }

# Flutter Local Notifications
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# Flutter TTS (Text-to-Speech)
-keep class com.eyedeadevelopment.fluttertts.** { *; }

# Firebase Cloud Messaging (FCM) — CRITICAL for background notifications
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-keep class com.google.firebase.messaging.FirebaseMessagingService { *; }
-keep class com.google.firebase.messaging.RemoteMessage { *; }

# Google Text-to-Speech engine — CRITICAL for TTS from background service
-keep class com.google.android.tts.** { *; }

# SharedPreferences — required by BackgroundServiceManager and FCM handler
-keep class androidx.preference.** { *; }

# Ignore missing Play Core deferred components references
-dontwarn com.google.android.play.core.**

