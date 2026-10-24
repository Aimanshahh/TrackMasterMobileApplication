import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/models/share_link_model.dart';
import 'package:track_master/services/api_service.dart';

/// Handles the network REST POST queries for generating live tracking share links.
class ShareLocationService {
  ShareLocationService._();

  static final ShareLocationService instance = ShareLocationService._();

  /// GET request targeting the TrackMaster API to create a live share link.
  Future<ShareLinkModel> createShareLink({
    required String hash,
    required int deviceId,
    required String expirationDate,
  }) async {
    final Map<String, dynamic> response = await ApiService.instance.get(
      ApiConstants.shareLocation,
      queryParameters: <String, dynamic>{
        'user_api_hash': hash,
        'device_id': deviceId,
        'expiration_date': expirationDate,
      },
      options: Options(
        headers: const <String, String>{
          'Accept': 'application/json',
        },
      ),
    );

    log('Raw API Response for createShareLink: $response');

    return ShareLinkModel.fromMap(response);
  }
}
