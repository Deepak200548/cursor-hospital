import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/api_models.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8000'; // Change to your backend URL
  late final Dio _dio;
  String? _accessToken;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (_accessToken != null) {
          options.headers['Authorization'] = 'Bearer $_accessToken';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // Token expired, clear it
          await clearToken();
        }
        handler.next(error);
      },
    ));

    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString('access_token');
  }

  Future<void> _saveToken(String token) async {
    _accessToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', token);
  }

  Future<void> clearToken() async {
    _accessToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
  }

  bool get isAuthenticated => _accessToken != null;

  // Authentication Methods
  Future<OTPResponse> sendOTP(String phoneNumber) async {
    try {
      final response = await _dio.post('/send-otp/', data: {
        'phone_number': phoneNumber,
      });

      if (response.data == null) {
        throw Exception('No response data received from server');
      }

      return OTPResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    } catch (e) {
      throw Exception('Error sending OTP: ${e.toString()}');
    }
  }

  Future<AuthResponse> verifyOTP(String phoneNumber, String otp) async {
    try {
      final response = await _dio.post('/verify-otp/', data: {
        'phone_number': phoneNumber,
        'otp': otp,
      });

      if (response.data == null) {
        throw Exception('No response data received from server');
      }

      final authResponse = AuthResponse.fromJson(response.data);
      await _saveToken(authResponse.access_token);
      return authResponse;
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    } catch (e) {
      throw Exception('Error verifying OTP: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> getProtectedRoute() async {
    try {
      final response = await _dio.get('/protected-route');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Patient Methods
  Future<Patient> createPatient(dynamic patientData) async {
    try {
      Map<String, dynamic> data;
      if (patientData is Patient) {
        data = patientData.toJson();
      } else if (patientData is Map<String, dynamic>) {
        data = patientData;
      } else {
        throw Exception('Invalid patient data type');
      }
      
      final response = await _dio.post('/patients/', data: data);
      
      if (response.data == null) {
        throw Exception('No response data received from server');
      }
      
      return Patient.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    } catch (e) {
      throw Exception('Error creating patient: ${e.toString()}');
    }
  }

  Future<List<Patient>> getPatients() async {
    try {
      final response = await _dio.get('/patients/');
      return (response.data as List)
          .map((json) => Patient.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Patient> getPatient(String id) async {
    try {
      final response = await _dio.get('/patients/$id');
      return Patient.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Patient> updatePatient(String id, Patient patient) async {
    try {
      final response = await _dio.put('/patients/$id', data: patient.toJson());
      return Patient.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deletePatient(String id) async {
    try {
      await _dio.delete('/patients/$id');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Doctor Methods
  Future<Doctor> createDoctor(Doctor doctor) async {
    try {
      final response = await _dio.post('/doctors/', data: doctor.toJson());
      return Doctor.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Doctor>> getDoctors() async {
    try {
      final response = await _dio.get('/doctors/');
      return (response.data as List)
          .map((json) => Doctor.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Doctor> getDoctor(String id) async {
    try {
      final response = await _dio.get('/doctors/$id');
      return Doctor.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Doctor> updateDoctor(String id, Doctor doctor) async {
    try {
      final response = await _dio.put('/doctors/$id', data: doctor.toJson());
      return Doctor.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteDoctor(String id) async {
    try {
      await _dio.delete('/doctors/$id');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Appointment Methods
  Future<Map<String, dynamic>> bookAppointment(AppointmentRequest request) async {
    try {
      final response = await _dio.post('/book_appointment/', data: request.toJson());
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> approveAppointment(String appointmentId) async {
    try {
      final response = await _dio.post('/approve_appointment/', data: {
        'appointment_id': appointmentId,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Appointment>> getAppointments() async {
    try {
      final response = await _dio.get('/appointments/');
      return (response.data as List)
          .map((json) => Appointment.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Appointment> getAppointment(String id) async {
    try {
      final response = await _dio.get('/appointments/$id');
      return Appointment.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Appointment> updateAppointment(String id, Appointment appointment) async {
    try {
      final response = await _dio.put('/appointments/$id', data: appointment.toJson());
      return Appointment.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteAppointment(String id) async {
    try {
      await _dio.delete('/appointments/$id');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Clinic Methods (for frontend display)
  Future<List<Clinic>> getClinics() async {
    try {
      // This would be a custom endpoint that returns clinic data formatted for the frontend
      final response = await _dio.get('/clinics/');
      return (response.data as List)
          .map((json) => Clinic.fromJson(json))
          .toList();
    } on DioException catch (e) {
      // For now, return mock data if the endpoint doesn't exist
      return _getMockClinics();
    }
  }

  // Mock data for clinics (remove when backend endpoint is ready)
  List<Clinic> _getMockClinics() {
    return [
      Clinic(
        id: '1',
        name: 'MedCare General Clinic',
        type: 'General Medicine',
        rating: 4.8,
        distance: 1.2,
        address: '123 Health Street, Medical District',
        isOpen: true,
        nextAvailable: '2:30 PM',
        specialties: ['General', 'Cardiology'],
        phone: '+1 234-567-8901',
      ),
      Clinic(
        id: '2',
        name: 'Dental Care Plus',
        type: 'Dental',
        rating: 4.6,
        distance: 2.1,
        address: '456 Smile Avenue, Downtown',
        isOpen: false,
        nextAvailable: 'Tomorrow 9:00 AM',
        specialties: ['Dental', 'Orthodontics'],
        phone: '+1 234-567-8902',
      ),
      Clinic(
        id: '3',
        name: 'Eye Vision Center',
        type: 'Ophthalmology',
        rating: 4.9,
        distance: 0.8,
        address: '789 Vision Boulevard, Central',
        isOpen: true,
        nextAvailable: '4:15 PM',
        specialties: ['Ophthalmology', 'Optometry'],
        phone: '+1 234-567-8903',
      ),
      Clinic(
        id: '4',
        name: 'Pediatric Health Hub',
        type: 'Pediatrics',
        rating: 4.7,
        distance: 3.5,
        address: '321 Kids Lane, Family District',
        isOpen: true,
        nextAvailable: '1:45 PM',
        specialties: ['Pediatrics', 'Immunization'],
        phone: '+1 234-567-8904',
      ),
    ];
  }


  // Error handling
  String _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.sendTimeout:
        return 'Request timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Response timeout. Please try again.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = error.response?.data?['detail'] ?? 'An error occurred';
        return 'Error $statusCode: $message';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.connectionError:
        return 'Connection error. Please check your internet connection.';
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }
}
