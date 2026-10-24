import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/models/fuel_price_model.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/api_service.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_logger.dart';

/// Service class to handle REST API communications for fuel prices.
class FuelPriceService {
  FuelPriceService._();

  static final FuelPriceService instance = FuelPriceService._();

  static const String _tag = 'FuelPriceService';

  /// Fetches real-time fuel prices using the current user's api hash.
  Future<FuelPriceModel> getFuelPrices() async {
    final String? hash = SharedPreferenceService.instance.getApiHash();
    if (hash == null || hash.isEmpty) {
      throw const AppException(
        'Session expired. Please log in again.',
        statusCode: 401,
      );
    }

    try {
      AppLogger.i('[$_tag] Fetching fuel prices...');
      final Map<String, dynamic> response = await ApiService.instance.get(
        ApiConstants.fuelPrices,
        queryParameters: <String, dynamic>{'user_api_hash': hash},
      );

      return FuelPriceModel.fromMap(response);
    } catch (e) {
      AppLogger.e('[$_tag] Failed to load fuel prices: $e');
      rethrow;
    }
  }
}
