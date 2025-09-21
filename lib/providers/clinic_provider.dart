import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/api_models.dart';

class ClinicProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Clinic> _clinics = [];
  bool _isLoading = false;
  String? _error;
  String _selectedFilter = 'All';
  bool _isAvailableOnly = false;
  double _proximityRange = 5.0;

  // Getters
  List<Clinic> get clinics => _clinics;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedFilter => _selectedFilter;
  bool get isAvailableOnly => _isAvailableOnly;
  double get proximityRange => _proximityRange;

  // Filtered clinics
  List<Clinic> get filteredClinics {
    List<Clinic> filtered = _clinics;

    if (_selectedFilter != 'All') {
      filtered = filtered.where((clinic) => clinic.type == _selectedFilter).toList();
    }

    if (_isAvailableOnly) {
      filtered = filtered.where((clinic) => clinic.isOpen == true).toList();
    }

    filtered = filtered.where((clinic) => clinic.distance <= _proximityRange).toList();

    return filtered;
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Load clinics
  Future<void> loadClinics() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _clinics = await _apiService.getClinics();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Set filter
  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  // Set availability filter
  void setAvailableOnly(bool availableOnly) {
    _isAvailableOnly = availableOnly;
    notifyListeners();
  }

  // Set proximity range
  void setProximityRange(double range) {
    _proximityRange = range;
    notifyListeners();
  }

  // Book appointment
  Future<bool> bookAppointment(String doctorId, String patientId, DateTime appointmentDate) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final request = AppointmentRequest(
        patientId: patientId,
        doctorId: doctorId,
        appointmentDate: appointmentDate,
      );
      
      await _apiService.bookAppointment(request);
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
