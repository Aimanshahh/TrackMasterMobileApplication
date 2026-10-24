import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/models/profile_update_model.dart';
import 'package:track_master/models/user_model.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/api_service.dart';
import 'package:track_master/utils/app_exception.dart';

/// Handles REST API communications for updating user profile and password.
class ProfileService {
  ProfileService._();

  static final ProfileService instance = ProfileService._();

  /// GET [ApiConstants.getUserData]
  /// 
  /// Fetches user data using current API hash.
  Future<UserModel> getUserData() async {
    final String? hash = SharedPreferenceService.instance.getApiHash();
    if (hash == null || hash.isEmpty) {
      throw const AppException(
        'Session expired. Please log in again.',
        statusCode: 401,
      );
    }

    final Map<String, dynamic> response = await ApiService.instance.get(
      ApiConstants.getUserData,
      queryParameters: <String, dynamic>{
        'user_api_hash': hash,
      },
    );

    return UserModel.fromJson(response);
  }

  /// POST [ApiConstants.updateUserProfile]
  /// 
  /// Updates name and email.
  Future<ProfileUpdateModel> updateProfile({
    required String name,
    required String email,
  }) async {
    final String? hash = SharedPreferenceService.instance.getApiHash();
    if (hash == null || hash.isEmpty) {
      throw const AppException(
        'Session expired. Please log in again.',
        statusCode: 401,
      );
    }

    final Map<String, dynamic> response = await ApiService.instance.post(
      ApiConstants.updateUserProfile,
      data: <String, dynamic>{
        'user_api_hash': hash,
        'name': name,
        'email': email,
      },
    );

    return ProfileUpdateModel.fromMap(response);
  }

  /// POST [ApiConstants.updateUserProfile]
  /// 
  /// Updates password.
  Future<ProfileUpdateModel> updatePassword({
    required String password,
    required String passwordConfirmation,
  }) async {
    final String? hash = SharedPreferenceService.instance.getApiHash();
    if (hash == null || hash.isEmpty) {
      throw const AppException(
        'Session expired. Please log in again.',
        statusCode: 401,
      );
    }

    final Map<String, dynamic> response = await ApiService.instance.post(
      ApiConstants.updateUserProfile,
      data: <String, dynamic>{
        'user_api_hash': hash,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );

    return ProfileUpdateModel.fromMap(response);
  }
}
