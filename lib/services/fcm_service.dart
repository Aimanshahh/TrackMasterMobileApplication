
import 'dart:io';
import 'dart:convert';
import 'dart:developer';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class FcmService {
  // 🔥 REPLACE WITH YOUR LIVE SERVER URL
  static const String baseUrl = 'http://45.85.147.132';

  /// Saves the FCM token to your L8 Server
  static Future<void> saveTokenToServer(int userId) async {
    try {
      String? token = await FirebaseMessaging.instance.getToken();
      if (token == null) {
        log('FCM Token is null');
        return;
      }
      await _postToken(token, userId);
      
      // Listen for token refreshes
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        log('FCM Token Refreshed: $newToken');
        _postToken(newToken, userId);
      });
      
    } catch (e) {
      log('❌ Error saving FCM token: $e');
    }
  }

  static Future<void> _postToken(String token, int userId) async {
    final url = Uri.parse('$baseUrl/api/save-device-token');
    
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'token': token,
          'user_id': userId,
          'platform': Platform.isAndroid ? 'android' : 'ios', // requires import 'dart:io'
        }),
      );

      if (response.statusCode == 200) {
        log('✅ FCM Token successfully saved to L8 Server!');
      } else {
        log('❌ Failed to save FCM token: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      log('❌ Network Error saving FCM token: $e');
    }
  }
}