import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/api_models.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  bool _isLoading = false;
  String? _error;
  String? _currentPhoneNumber;
  String? _currentOTP;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get currentPhoneNumber => _currentPhoneNumber;
  String? get currentOTP => _currentOTP;
  bool get isAuthenticated => _apiService.isAuthenticated;

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Send OTP
  Future<bool> sendOTP(String phoneNumber) async {
    _isLoading = true;
    _error = null;
    _currentPhoneNumber = phoneNumber;
    notifyListeners();

    try {
      final response = await _apiService.sendOTP(phoneNumber);
      _currentOTP = response.otp; // For development - remove in production
      _isLoading = false;
      notifyListeners();
      return response.status == 'success';
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Verify OTP
  Future<bool> verifyOTP(String otp) async {
    if (_currentPhoneNumber == null) {
      _error = 'Phone number not found. Please try again.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.verifyOTP(_currentPhoneNumber!, otp);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _apiService.clearToken();
    _currentPhoneNumber = null;
    _currentOTP = null;
    _error = null;
    notifyListeners();
  }

  // Check authentication status
  Future<bool> checkAuthStatus() async {
    if (!_apiService.isAuthenticated) {
      return false;
    }

    try {
      await _apiService.getProtectedRoute();
      return true;
    } catch (e) {
      await logout();
      return false;
    }
  }

  // Create patient profile
  Future<bool> createPatientProfile(Map<String, dynamic> patientData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.createPatient(patientData);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
