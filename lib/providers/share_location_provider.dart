import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dio/dio.dart';

import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/share_location_service.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_snackbar.dart';
import 'package:track_master/utils/app_logger.dart';

/// Sharing mode for the Share Location bottom sheet.
enum ShareLocationMode { live, current }

class ShareLocationProvider extends ChangeNotifier {
  int? _selectedDeviceId;
  int _selectedDurationHours = 1;
  bool _isGeneratingLink = false;
  String? _trackingShareUrl;

  ShareLocationMode _selectedMode = ShareLocationMode.live;

  double? _currentLat;
  double? _currentLng;

  int? get selectedDeviceId => _selectedDeviceId;
  int get selectedDurationHours => _selectedDurationHours;
  bool get isGeneratingLink => _isGeneratingLink;
  String? get trackingShareUrl => _trackingShareUrl;
  ShareLocationMode get selectedMode => _selectedMode;

  final List<int> durationChoices = const [1, 2, 6, 12, 24];

  void selectDeviceId(int? deviceId) {
    if (_selectedDeviceId != deviceId) {
      _selectedDeviceId = deviceId;
      _trackingShareUrl = null;
      notifyListeners();
    }
  }

  void selectDuration(int hours) {
    if (_selectedDurationHours != hours) {
      _selectedDurationHours = hours;
      _trackingShareUrl = null;
      notifyListeners();
    }
  }

  void selectMode(ShareLocationMode mode) {
    if (_selectedMode != mode) {
      _selectedMode = mode;
      _trackingShareUrl = null;
      notifyListeners();
    }
  }

  void updateCurrentCoordinates(double? lat, double? lng) {
    _currentLat = lat;
    _currentLng = lng;
  }

  String calculateExpirationDate(int selectedHours) {
    final DateTime now = DateTime.now();
    final DateTime expiry = now.add(Duration(hours: selectedHours));
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(expiry);
  }

  void resetState() {
    _isGeneratingLink = false;
    _trackingShareUrl = null;
    notifyListeners();
  }

  Future<void> generateShareLink(
    BuildContext context, {
    int? hours,
  }) async {
    if (_selectedMode == ShareLocationMode.current) {
      await _generateCurrentLocationLink(context);
      return;
    }

    final int? deviceId = _selectedDeviceId;

    if (deviceId == null) {
      AppSnackbar.error(context, 'Please select a vehicle first.');
      return;
    }

    final String? hash = SharedPreferenceService.instance.getApiHash();

    if (hash == null || hash.isEmpty) {
      AppSnackbar.error(context, 'Session expired. Please log in again.');
      return;
    }

    _isGeneratingLink = true;
    _trackingShareUrl = null;
    notifyListeners();

    try {
      final int targetHours = hours ?? _selectedDurationHours;
      final String expirationDate = calculateExpirationDate(targetHours);

      final shareLink = await ShareLocationService.instance.createShareLink(
        hash: hash,
        deviceId: deviceId,
        expirationDate: expirationDate,
      );

      if (shareLink.status && shareLink.shareUrl != null) {
        _trackingShareUrl = _convertLiveShareUrlToDomain(shareLink.shareUrl!);
        AppSnackbar.success(context, 'Tracking link generated successfully!');
      } else {
        log(
          'Failed to generate share link: '
          'API returned status=${shareLink.status}, '
          'shareUrl=${shareLink.shareUrl}, '
          'rawMessage=${shareLink.message}, '
          'fullModel=${shareLink.toMap()}',
        );
        _trackingShareUrl = null;
        AppSnackbar.error(
          context,
          shareLink.message ?? 'Failed to generate tracking link.',
        );
      }
    } on AppException catch (e, stackTrace) {
      log('Failed to generate share link (AppException): ${e.message}\n$e');
      AppLogger.e(
        'Failed to generate share link (AppException)',
        error: e,
        stackTrace: stackTrace,
      );
      _trackingShareUrl = null;
      AppSnackbar.error(context, e.message);
    } catch (e, stackTrace) {
      debugPrint('Failed to generate share link (Unexpected): $e\n$stackTrace');
      AppLogger.e(
        'Failed to generate share link (Unexpected)',
        error: e,
        stackTrace: stackTrace,
      );
      _trackingShareUrl = null;
      AppSnackbar.error(
          context, 'An unexpected error occurred. Please try again.');
    } finally {
      _isGeneratingLink = false;
      notifyListeners();
    }
  }

  String _convertLiveShareUrlToDomain(String rawUrl) {
    final Uri? uri = Uri.tryParse(rawUrl);

    if (uri == null) {
      return rawUrl;
    }

    if (uri.hasScheme && uri.host.isNotEmpty) {
      return uri
          .replace(
            scheme: 'https',
            host: 'trackmaster.pk',
          )
          .toString();
    }

    if (rawUrl.startsWith('/')) {
      return 'https://trackmaster.pk$rawUrl';
    }

    return rawUrl;
  }

  Future<void> _generateCurrentLocationLink(BuildContext context) async {
    final double? lat = _currentLat;
    final double? lng = _currentLng;

    if (lat == null || lng == null) {
      AppSnackbar.error(context, 'Current location is not available.');
      return;
    }

    _isGeneratingLink = true;
    _trackingShareUrl = null;
    notifyListeners();

    _trackingShareUrl =
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng';

    AppSnackbar.success(context, 'Location link generated successfully!');

    _isGeneratingLink = false;
    notifyListeners();
  }

  Future<void> shareSystem(BuildContext context) async {
    final String? url = _trackingShareUrl;

    if (url == null || url.isEmpty) {
      AppSnackbar.error(context, 'No tracking link available to share.');
      return;
    }

    final bool isCurrentLocation = _selectedMode == ShareLocationMode.current;

    final String shareText = isCurrentLocation
        ? 'Track my current location here: $url'
        : 'Track my live location here: $url';

    try {
      await Share.share(
        shareText,
        subject: isCurrentLocation
            ? 'Current Location Link'
            : 'Live Tracking Link',
      );
    } catch (e, stackTrace) {
      debugPrint('Error sharing location via system sheet: $e\n$stackTrace');
      AppLogger.e(
        'Error sharing location via system sheet',
        error: e,
        stackTrace: stackTrace,
      );
      AppSnackbar.error(context, 'Could not trigger native sharing sheet.');
    }
  }

  Future<void> shareWhatsApp(BuildContext context) async {
    final String? url = _trackingShareUrl;

    if (url == null || url.isEmpty) {
      AppSnackbar.error(context, 'No tracking link available to share.');
      return;
    }

    final bool isCurrentLocation = _selectedMode == ShareLocationMode.current;

    final String messageText = isCurrentLocation
        ? 'Track my current location here:\n$url'
        : 'Track my live location here:\n$url';

    final String text = Uri.encodeComponent(messageText);

    final Uri whatsappUrl = Uri.parse('whatsapp://send?text=$text');
    final Uri whatsappWebUrl = Uri.parse('https://wa.me/?text=$text');

    try {
      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl);
      } else if (await canLaunchUrl(whatsappWebUrl)) {
        await launchUrl(whatsappWebUrl, mode: LaunchMode.externalApplication);
      } else {
        AppSnackbar.error(context, 'WhatsApp is not installed on this device.');
      }
    } catch (e, stackTrace) {
      debugPrint('Error launching WhatsApp for sharing: $e\n$stackTrace');
      AppLogger.e(
        'Error launching WhatsApp for sharing',
        error: e,
        stackTrace: stackTrace,
      );
      AppSnackbar.error(context, 'Failed to launch WhatsApp.');
    }
  }
}