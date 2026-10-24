import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:track_master/models/complaint/complaint_model.dart';
import 'package:track_master/services/complaint_service.dart';
import 'package:track_master/utils/app_snackbar.dart';
import 'package:track_master/navigations/nav.dart';

/// Provider that manages all state, validation, and submission logic for Register Complaint.
class ComplaintProvider extends ChangeNotifier {
  // ─── Controllers ──────────────────────────────────────────────────────────
  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController vehicleController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  // ─── Selected Options ──────────────────────────────────────────────────────
  String _selectedComplaintType = 'Location Issue';
  String get selectedComplaintType => _selectedComplaintType;

  String _selectedPriority = 'Normal';
  String get selectedPriority => _selectedPriority;

  // ─── Loading State ────────────────────────────────────────────────────────
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // ─── Validation Errors ─────────────────────────────────────────────────────
  String? _nameError;
  String? get nameError => _nameError;

  String? _mobileError;
  String? get mobileError => _mobileError;

  String? _vehicleError;
  String? get vehicleError => _vehicleError;

  String? _detailsError;
  String? get detailsError => _detailsError;

  String? _cityError;
  String? get cityError => _cityError;

  String? _emailError;
  String? get emailError => _emailError;

  // ─── Mutators ──────────────────────────────────────────────────────────────
  void setComplaintType(String type) {
    _selectedComplaintType = type;
    notifyListeners();
  }

  void setPriority(String priority) {
    _selectedPriority = priority;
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
    _vehicleError = null;
    _detailsError = null;
    _cityError = null;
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
      final RegExp phoneRegExp =
          RegExp(r'^\+?[0-9\s\-]{7,15}$');

      if (!phoneRegExp.hasMatch(mobile)) {
        _mobileError =
            'Please enter a valid phone number';
        isValid = false;
      }
    }

    // 3. Vehicle Number
    if (vehicleController.text.trim().isEmpty) {
      _vehicleError =
          'Vehicle Number is required';
      isValid = false;
    }

    // 4. Complaint Details
    if (detailsController.text.trim().isEmpty) {
      _detailsError =
          'Complaint Details are required';
      isValid = false;
    }

    // 5. City
    if (cityController.text.trim().isEmpty) {
      _cityError = 'City is required';
      isValid = false;
    }

    // 6. Email
    final String email =
        emailController.text.trim();

    if (email.isEmpty) {
      _emailError =
          'Email Address is required';
      isValid = false;
    } else {
      final RegExp emailRegExp =
          RegExp(
        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      );

      if (!emailRegExp.hasMatch(email)) {
        _emailError =
            'Please enter a valid email address';
        isValid = false;
      }
    }

    notifyListeners();

    return isValid;
  }

  // ─── Submission Logic ──────────────────────────────────────────────────────
  Future<void> submitComplaintForm(
    BuildContext context,
  ) async {
    if (_isLoading) {
      return;
    }

    if (!validateForm()) {
      AppSnackbar.error(
        context,
        'Please fix validation errors first.',
      );
      return;
    }

    _setLoading(true);

    final ComplaintModel complaint =
        ComplaintModel(
      clientName:
          nameController.text.trim(),
      mobileNumber:
          mobileController.text.trim(),
      vehicleNumber:
          vehicleController.text.trim(),
      complaintType:
          _selectedComplaintType,
      complaintDetails:
          detailsController.text.trim(),
      city:
          cityController.text.trim(),
      priority:
          _selectedPriority,
      clientEmailAddress:
          emailController.text.trim(),
    );

    try {
      log(
        '[ComplaintProvider] '
        'Starting complaint submission...',
      );

      await ComplaintService.instance
          .submitComplaint(complaint);

      log(
        '[ComplaintProvider] '
        'Complaint submission completed successfully.',
      );

      if (context.mounted) {
        AppSnackbar.success(
          context,
          'Complaint submitted successfully.\n'
          'Our support team will review your request shortly.',
        );
      }

      // Clear the form fields and reset selection defaults.
      clearForm();

      // Pop back to the previous screen.
      Nav.back();
    } catch (e, stackTrace) {
      // ----------------------------------------------------------
      // IMPORTANT:
      //
      // DO NOT hide the real error anymore.
      // We need to see exactly what Google Forms / Dio returned.
      // ----------------------------------------------------------

      log(
        '[ComplaintProvider] '
        'Complaint submission FAILED.',
      );

      log(
        '[ComplaintProvider] '
        'Error: $e',
      );

      log(
        '[ComplaintProvider] '
        'Stack trace: $stackTrace',
      );

      if (context.mounted) {
        AppSnackbar.error(
          context,
          'Complaint submission failed:\n$e',
        );
      }
    } finally {
      _setLoading(false);
    }
  }

  // ─── Clear Form ────────────────────────────────────────────────────────────
  void clearForm() {
    nameController.clear();
    mobileController.clear();
    vehicleController.clear();
    detailsController.clear();
    cityController.clear();
    emailController.clear();

    _selectedComplaintType =
        'Location Issue';

    _selectedPriority =
        'Normal';

    _nameError = null;
    _mobileError = null;
    _vehicleError = null;
    _detailsError = null;
    _cityError = null;
    _emailError = null;

    notifyListeners();
  }

  // ─── Clean Up ──────────────────────────────────────────────────────────────
  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    vehicleController.dispose();
    detailsController.dispose();
    cityController.dispose();
    emailController.dispose();

    super.dispose();
  }
}