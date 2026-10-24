import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:track_master/models/buy_tracker/buy_tracker_model.dart';
import 'package:track_master/services/buy_tracker_service.dart';
import 'package:track_master/utils/app_snackbar.dart';
import 'package:track_master/navigations/nav.dart';

/// Provider that manages all state, validation, and submission logic for Buy New Tracker.
class BuyTrackerProvider extends ChangeNotifier {
  // ─── Controllers ──────────────────────────────────────────────────────────
  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController numberOfVehiclesController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController instructionController = TextEditingController();

  // ─── Selected Options ──────────────────────────────────────────────────────
  String _selectedVehicleType = 'Commercial';
  String get selectedVehicleType => _selectedVehicleType;

  String _selectedNeedInstallation = 'Yes';
  String get selectedNeedInstallation => _selectedNeedInstallation;

  // ─── Loading State ────────────────────────────────────────────────────────
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // ─── Validation Errors ─────────────────────────────────────────────────────
  String? _nameError;
  String? get nameError => _nameError;

  String? _mobileError;
  String? get mobileError => _mobileError;

  String? _cityError;
  String? get cityError => _cityError;

  String? _numberOfVehiclesError;
  String? get numberOfVehiclesError => _numberOfVehiclesError;

  String? _emailError;
  String? get emailError => _emailError;

  // ─── Mutators ──────────────────────────────────────────────────────────────
  void setVehicleType(String type) {
    _selectedVehicleType = type;
    notifyListeners();
  }

  void setNeedInstallation(String need) {
    _selectedNeedInstallation = need;
    notifyListeners();
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  // ─── Form Validation ───────────────────────────────────────────────────────
  bool validateForm() {
    bool isValid = true;

    // Reset errors
    _nameError = null;
    _mobileError = null;
    _cityError = null;
    _numberOfVehiclesError = null;
    _emailError = null;

    // 1. Client Name
    if (nameController.text.trim().isEmpty) {
      _nameError = 'Client Name is required';
      isValid = false;
    }

    // 2. Mobile Number
    final String mobile = mobileController.text.trim();
    if (mobile.isEmpty) {
      _mobileError = 'Mobile Number is required';
      isValid = false;
    } else {
      final RegExp phoneRegExp = RegExp(r'^\+?[0-9\s\-]{7,15}$');
      if (!phoneRegExp.hasMatch(mobile)) {
        _mobileError = 'Please enter a valid phone number';
        isValid = false;
      }
    }

    // 3. City
    if (cityController.text.trim().isEmpty) {
      _cityError = 'City is required';
      isValid = false;
    }

    // 4. Number of Vehicles
    final String numVehicles = numberOfVehiclesController.text.trim();
    if (numVehicles.isEmpty) {
      _numberOfVehiclesError = 'Number of Vehicles is required';
      isValid = false;
    } else {
      final int? count = int.tryParse(numVehicles);
      if (count == null || count <= 0) {
        _numberOfVehiclesError = 'Please enter a valid positive number';
        isValid = false;
      }
    }

    // 5. Email
    final String email = emailController.text.trim();
    if (email.isEmpty) {
      _emailError = 'Email Address is required';
      isValid = false;
    } else {
      final RegExp emailRegExp =
          RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
      if (!emailRegExp.hasMatch(email)) {
        _emailError = 'Please enter a valid email address';
        isValid = false;
      }
    }

    notifyListeners();
    return isValid;
  }

  // ─── Submission Logic ──────────────────────────────────────────────────────
  Future<void> submitBuyTrackerForm(BuildContext context) async {
    if (_isLoading) return;

    if (!validateForm()) {
      AppSnackbar.error(context, 'Please fix validation errors first.');
      return;
    }

    _setLoading(true);

    final BuyTrackerModel query = BuyTrackerModel(
      clientName: nameController.text.trim(),
      mobileNumber: mobileController.text.trim(),
      city: cityController.text.trim(),
      vehicleType: _selectedVehicleType,
      numberOfVehicles: numberOfVehiclesController.text.trim(),
      needInstallation: _selectedNeedInstallation,
      clientEmailAddress: emailController.text.trim(),
      instructionIfAny: instructionController.text.trim(),
    );

    try {
      await BuyTrackerService.instance.submitBuyTracker(query);

      if (context.mounted) {
        AppSnackbar.success(
          context,
          'Request submitted successfully.\nOur sales team will contact you shortly.',
        );
      }

      clearForm();
      Nav.back();
    } catch (e) {
      log("BuyTrackerProvider Error: ${e.toString()}");
      if (context.mounted) {
        AppSnackbar.error(
          context,
          'Failed to submit request. Please check your internet connection and try again.',
        );
      }
    } finally {
      _setLoading(false);
    }
  }

  void clearForm() {
    nameController.clear();
    mobileController.clear();
    cityController.clear();
    numberOfVehiclesController.clear();
    emailController.clear();
    instructionController.clear();
    _selectedVehicleType = 'Commercial';
    _selectedNeedInstallation = 'Yes';
    _nameError = null;
    _mobileError = null;
    _cityError = null;
    _numberOfVehiclesError = null;
    _emailError = null;
    notifyListeners();
  }

  // ─── Clean Up ──────────────────────────────────────────────────────────────
  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    cityController.dispose();
    numberOfVehiclesController.dispose();
    emailController.dispose();
    instructionController.dispose();
    super.dispose();
  }
}
