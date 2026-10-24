import 'package:flutter/material.dart';

// Provider Class for Dropdown Button
class FuelRateProvider extends ChangeNotifier {
  String _selectedRateOption = 'Rate NCT of';

  String get selectedRateOption => _selectedRateOption;

  void setSelectedRateOption(String newValue) {
    _selectedRateOption = newValue;
    notifyListeners();
  }
}

