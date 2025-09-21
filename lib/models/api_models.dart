// Base API Response
class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final String? error;

  ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.error,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      message: json['message'],
      data: json['data'],
      error: json['error'],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data,
      'error': error,
    };
  }
}

// Authentication Models
class OTPRequest {
  final String phone_number;

  OTPRequest({required this.phone_number});

  factory OTPRequest.fromJson(Map<String, dynamic> json) {
    return OTPRequest(phone_number: json['phone_number']);
  }
  
  Map<String, dynamic> toJson() {
    return {'phone_number': phone_number};
  }
}

class OTPResponse {
  final String status;
  final String? otp;

  OTPResponse({required this.status, this.otp});

  factory OTPResponse.fromJson(Map<String, dynamic> json) {
    return OTPResponse(
      status: json['status']?.toString() ?? '',
      otp: json['otp']?.toString(),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'otp': otp,
    };
  }
}

class OTPVerifyRequest {
  final String phone_number;
  final String otp;

  OTPVerifyRequest({required this.phone_number, required this.otp});

  factory OTPVerifyRequest.fromJson(Map<String, dynamic> json) {
    return OTPVerifyRequest(
      phone_number: json['phone_number'],
      otp: json['otp'],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'phone_number': phone_number,
      'otp': otp,
    };
  }
}

class AuthResponse {
  final String access_token;
  final String tokenType;

  AuthResponse({required this.access_token, required this.tokenType});

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      access_token: json['access_token']?.toString() ?? '',
      tokenType: json['token_type']?.toString() ?? 'bearer',
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'access_token': access_token,
      'token_type': tokenType,
    };
  }
}

// Patient Models
class Patient {
  final String? id;
  final String name;
  final int age;
  final String gender;
  final ContactInfo contact_info;
  final List<String> medical_history;
  final List<String> current_medications;
  final String blood_group;
  final EmergencyContact emergency_contact;
  final InsuranceDetails insurance_details;
  final List<String> appointments;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Patient({
    this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.contact_info,
    required this.medical_history,
    required this.current_medications,
    required this.blood_group,
    required this.emergency_contact,
    required this.insurance_details,
    required this.appointments,
    this.createdAt,
    this.updatedAt,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['_id']?.toString(),
      name: json['name']?.toString() ?? '',
      age: json['age'] ?? 0,
      gender: json['gender']?.toString() ?? '',
      contact_info: ContactInfo.fromJson(json['contact_info'] ?? {}),
      medical_history: List<String>.from(json['medical_history'] ?? []),
      current_medications: List<String>.from(json['current_medications'] ?? []),
      blood_group: json['blood_group']?.toString() ?? '',
      emergency_contact: EmergencyContact.fromJson(json['emergency_contact'] ?? {}),
      insurance_details: InsuranceDetails.fromJson(json['insurance_details'] ?? {}),
      appointments: List<String>.from(json['appointments'] ?? []),
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'age': age,
      'gender': gender,
      'contact_info': contact_info.toJson(),
      'medical_history': medical_history,
      'current_medications': current_medications,
      'blood_group': blood_group,
      'emergency_contact': emergency_contact.toJson(),
      'insurance_details': insurance_details.toJson(),
      'appointments': appointments,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

class ContactInfo {
  final String phone;
  final String email;
  final String address;

  ContactInfo({required this.phone, required this.email, required this.address});

  factory ContactInfo.fromJson(Map<String, dynamic> json) {
    return ContactInfo(
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'email': email,
      'address': address,
    };
  }
}

class EmergencyContact {
  final String name;
  final String relation;
  final String phone;

  EmergencyContact({required this.name, required this.relation, required this.phone});

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      name: json['name']?.toString() ?? '',
      relation: json['relation']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'relation': relation,
      'phone': phone,
    };
  }
}

class InsuranceDetails {
  final String provider;
  final String policyNumber;
  final String validity;

  InsuranceDetails({required this.provider, required this.policyNumber, required this.validity});

  factory InsuranceDetails.fromJson(Map<String, dynamic> json) {
    return InsuranceDetails(
      provider: json['provider']?.toString() ?? '',
      policyNumber: json['policy_number']?.toString() ?? '',
      validity: json['validity']?.toString() ?? '',
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'provider': provider,
      'policy_number': policyNumber,
      'validity': validity,
    };
  }
}

// Doctor Models
class Doctor {
  final String? id;
  final String name;
  final String specialization;
  final List<String> qualifications;
  final ContactInfo contact_info;
  final int experienceYears;
  final List<String> patients;
  final Map<String, String> schedule;
  final String address;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Doctor({
    this.id,
    required this.name,
    required this.specialization,
    required this.qualifications,
    required this.contact_info,
    required this.experienceYears,
    required this.patients,
    required this.schedule,
    required this.address,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['_id']?.toString(),
      name: json['name'],
      specialization: json['specialization'],
      qualifications: List<String>.from(json['qualifications'] ?? []),
      contact_info: ContactInfo.fromJson(json['contact_info']),
      experienceYears: json['experience_years'],
      patients: List<String>.from(json['patients'] ?? []),
      schedule: Map<String, String>.from(json['schedule'] ?? {}),
      address: json['address'],
      status: json['status'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'specialization': specialization,
      'qualifications': qualifications,
      'contact_info': contact_info.toJson(),
      'experience_years': experienceYears,
      'patients': patients,
      'schedule': schedule,
      'address': address,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

// Appointment Models
class Appointment {
  final String? id;
  final String patientId;
  final String doctorId;
  final DateTime appointmentDate;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Appointment({
    this.id,
    required this.patientId,
    required this.doctorId,
    required this.appointmentDate,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['_id']?.toString(),
      patientId: json['patient_id'],
      doctorId: json['doctor_id'],
      appointmentDate: DateTime.parse(json['appointment_date']),
      status: json['status'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'patient_id': patientId,
      'doctor_id': doctorId,
      'appointment_date': appointmentDate.toIso8601String(),
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

class AppointmentRequest {
  final String patientId;
  final String doctorId;
  final DateTime appointmentDate;

  AppointmentRequest({
    required this.patientId,
    required this.doctorId,
    required this.appointmentDate,
  });

  factory AppointmentRequest.fromJson(Map<String, dynamic> json) {
    return AppointmentRequest(
      patientId: json['patient_id'],
      doctorId: json['doctor_id'],
      appointmentDate: DateTime.parse(json['appointment_date']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'patient_id': patientId,
      'doctor_id': doctorId,
      'appointment_date': appointmentDate.toIso8601String(),
    };
  }
}

class AppointmentApproveRequest {
  final String appointmentId;

  AppointmentApproveRequest({required this.appointmentId});

  factory AppointmentApproveRequest.fromJson(Map<String, dynamic> json) {
    return AppointmentApproveRequest(appointmentId: json['appointment_id']);
  }
  
  Map<String, dynamic> toJson() {
    return {'appointment_id': appointmentId};
  }
}

// Clinic Models (for frontend display)
class Clinic {
  final String id;
  final String name;
  final String type;
  final double rating;
  final double distance;
  final String address;
  final bool isOpen;
  final String nextAvailable;
  final List<String> specialties;
  final String phone;

  Clinic({
    required this.id,
    required this.name,
    required this.type,
    required this.rating,
    required this.distance,
    required this.address,
    required this.isOpen,
    required this.nextAvailable,
    required this.specialties,
    required this.phone,
  });

  factory Clinic.fromJson(Map<String, dynamic> json) {
    return Clinic(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      rating: json['rating'].toDouble(),
      distance: json['distance'].toDouble(),
      address: json['address'],
      isOpen: json['is_open'],
      nextAvailable: json['next_available'],
      specialties: List<String>.from(json['specialties'] ?? []),
      phone: json['phone'],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'rating': rating,
      'distance': distance,
      'address': address,
      'is_open': isOpen,
      'next_available': nextAvailable,
      'specialties': specialties,
      'phone': phone,
    };
  }
}