import 'package:flutter/material.dart';
import 'package:track_master/prefs/shared_preference_service.dart';

class NavBarProvider extends ChangeNotifier {
  int _isSelected = 0;

  NavBarProvider() {
    _isSelected = SharedPreferenceService.instance.getDefaultScreenIndex();
  }

  int get isSelected => _isSelected;

  void setIndex(int index) {
    _isSelected = index;
    notifyListeners();
  }

  Future<void> updateDefaultIndex(int index) async {
    await SharedPreferenceService.instance.saveDefaultScreenIndex(index);
    _isSelected = index;
    notifyListeners();
  }
}
