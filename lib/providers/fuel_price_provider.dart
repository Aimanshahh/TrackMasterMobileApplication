import 'package:flutter/material.dart';
import 'package:track_master/models/fuel_price_model.dart';
import 'package:track_master/services/fuel_price_service.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_logger.dart';
import 'package:track_master/utils/app_snackbar.dart';
import 'package:track_master/prefs/shared_preference_service.dart';

/// Provider holding the business logic and state for the Fuel Prices widget.
class FuelPriceProvider extends ChangeNotifier {
  static const String _tag = 'FuelPriceProvider';

  bool _isLoading = false;
  bool _hasError = false;
  String _errorMessage = '';
  FuelPriceModel? _fuelPrice;

  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  String get errorMessage => _errorMessage;
  FuelPriceModel? get fuelPrice => _fuelPrice;

  /// Fetches real-time fuel prices from the API.
  Future<void> fetchFuelPrices({
    bool showLoader = true,
    BuildContext? context,
  }) async {
    if (showLoader) {
      _isLoading = true;
      _hasError = false;
      _errorMessage = '';
      notifyListeners();
    }

    try {
      final FuelPriceModel prices =
          await FuelPriceService.instance.getFuelPrices();
      _fuelPrice = prices;
      final prefs = SharedPreferenceService.instance;
      await prefs.saveCachedPetrolPrice(prices.petrol);
      await prefs.saveCachedDieselPrice(prices.diesel);
      await prefs.saveCachedLpgPrice(prices.lpg);
      await prefs.saveCachedCngPrice(prices.cng);
      _hasError = false;
      _errorMessage = '';
    } on AppException catch (e) {
      _hasError = true;
      _errorMessage = e.message;
      AppLogger.w('[$_tag] AppException fetching fuel prices: ${e.message}');
      if (context != null && context.mounted) {
        AppSnackbar.error(context, e.message);
      }
    } catch (e) {
      _hasError = true;
      _errorMessage = 'Failed to load fuel rates';
      AppLogger.e('[$_tag] Unknown error fetching fuel prices: $e');
      if (context != null && context.mounted) {
        AppSnackbar.error(context, _errorMessage);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
