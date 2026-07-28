import 'dart:convert';

// ─────────────────────────────────────────────
// User Role & Unified Auth User
// ─────────────────────────────────────────────
enum UserRole { admin, doctor, patient }

class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });
}

// ─────────────────────────────────────────────
// Hospital — The top-level entity
// ─────────────────────────────────────────────
class Hospital {
  final String id;
  final String name;
  final String address;
  final String phone;
  final String email;
  final String licenseNumber;
  final String type; // General, Specialist, Clinic, Teaching
  final String adminName;
  final String adminEmail;
  final DateTime registrationDate;

  Hospital({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.email,
    required this.licenseNumber,
    required this.type,
    required this.adminName,
    required this.adminEmail,
    required this.registrationDate,
  });

  factory Hospital.fromJson(Map<String, dynamic> json) {
    return Hospital(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      licenseNumber: json['license_number'] as String,
      type: json['type'] as String,
      adminName: json['admin_name'] as String,
      adminEmail: json['admin_email'] as String,
      registrationDate: DateTime.parse(
        json['registration_date'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'email': email,
      'license_number': licenseNumber,
      'type': type,
      'admin_name': adminName,
      'admin_email': adminEmail,
      'registration_date': registrationDate.toIso8601String(),
    };
  }
}

// ─────────────────────────────────────────────
// Doctor — Belongs to a Hospital
// ─────────────────────────────────────────────
class Doctor {
  final String id;
  final String hospitalId;
  final String name;
  final String email;
  final String phone;
  final String gender;
  final String specialization;
  final String qualification;
  final String licenseNumber;
  final String department;
  final int yearsOfExperience;
  final double consultationFee;
  final String bio;
  final Map<String, dynamic> availabilityHours;

  Doctor({
    required this.id,
    required this.hospitalId,
    required this.name,
    required this.email,
    required this.phone,
    required this.gender,
    required this.specialization,
    required this.qualification,
    required this.licenseNumber,
    required this.department,
    required this.yearsOfExperience,
    required this.consultationFee,
    required this.bio,
    required this.availabilityHours,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> avail = {};
    if (json['availability_hours'] != null) {
      if (json['availability_hours'] is String) {
        avail = jsonDecode(json['availability_hours']) as Map<String, dynamic>;
      } else {
        avail = Map<String, dynamic>.from(json['availability_hours'] as Map);
      }
    }

    return Doctor(
      id: json['id'] as String,
      hospitalId: (json['hospital_id'] ?? '') as String,
      name: json['name'] as String,
      email: (json['email'] ?? '') as String,
      phone: (json['phone'] ?? '') as String,
      gender: (json['gender'] ?? '') as String,
      specialization: (json['specialization'] ?? '') as String,
      qualification: (json['qualification'] ?? '') as String,
      licenseNumber: (json['license_number'] ?? '') as String,
      department: (json['department'] ?? '') as String,
      yearsOfExperience: (json['years_of_experience'] as num?)?.toInt() ?? 0,
      consultationFee: (json['consultation_fee'] as num?)?.toDouble() ?? 0.0,
      bio: (json['bio'] ?? '') as String,
      availabilityHours: avail,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hospital_id': hospitalId,
      'name': name,
      'email': email,
      'phone': phone,
      'gender': gender,
      'specialization': specialization,
      'qualification': qualification,
      'license_number': licenseNumber,
      'department': department,
      'years_of_experience': yearsOfExperience,
      'consultation_fee': consultationFee,
      'bio': bio,
      'availability_hours': availabilityHours,
    };
  }

  Doctor copyWith({
    String? id,
    String? hospitalId,
    String? name,
    String? email,
    String? phone,
    String? gender,
    String? specialization,
    String? qualification,
    String? licenseNumber,
    String? department,
    int? yearsOfExperience,
    double? consultationFee,
    String? bio,
    Map<String, dynamic>? availabilityHours,
  }) {
    return Doctor(
      id: id ?? this.id,
      hospitalId: hospitalId ?? this.hospitalId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      specialization: specialization ?? this.specialization,
      qualification: qualification ?? this.qualification,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      department: department ?? this.department,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      consultationFee: consultationFee ?? this.consultationFee,
      bio: bio ?? this.bio,
      availabilityHours: availabilityHours ?? this.availabilityHours,
    );
  }
}

// ─────────────────────────────────────────────
// Nurse — Belongs to a Hospital (NEW)
// ─────────────────────────────────────────────
class Nurse {
  final String id;
  final String hospitalId;
  final String name;
  final String email;
  final String phone;
  final String gender;
  final String qualification;
  final String department;
  final String shift; // Morning, Afternoon, Night
  final String specialization;
  final int yearsOfExperience;

  Nurse({
    required this.id,
    required this.hospitalId,
    required this.name,
    required this.email,
    required this.phone,
    required this.gender,
    required this.qualification,
    required this.department,
    required this.shift,
    required this.specialization,
    required this.yearsOfExperience,
  });

  factory Nurse.fromJson(Map<String, dynamic> json) {
    return Nurse(
      id: json['id'] as String,
      hospitalId: (json['hospital_id'] ?? '') as String,
      name: json['name'] as String,
      email: (json['email'] ?? '') as String,
      phone: (json['phone'] ?? '') as String,
      gender: (json['gender'] ?? '') as String,
      qualification: (json['qualification'] ?? '') as String,
      department: (json['department'] ?? '') as String,
      shift: (json['shift'] ?? 'Morning') as String,
      specialization: (json['specialization'] ?? '') as String,
      yearsOfExperience: (json['years_of_experience'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hospital_id': hospitalId,
      'name': name,
      'email': email,
      'phone': phone,
      'gender': gender,
      'qualification': qualification,
      'department': department,
      'shift': shift,
      'specialization': specialization,
      'years_of_experience': yearsOfExperience,
    };
  }

  Nurse copyWith({
    String? id,
    String? hospitalId,
    String? name,
    String? email,
    String? phone,
    String? gender,
    String? qualification,
    String? department,
    String? shift,
    String? specialization,
    int? yearsOfExperience,
  }) {
    return Nurse(
      id: id ?? this.id,
      hospitalId: hospitalId ?? this.hospitalId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      qualification: qualification ?? this.qualification,
      department: department ?? this.department,
      shift: shift ?? this.shift,
      specialization: specialization ?? this.specialization,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
    );
  }
}

// ─────────────────────────────────────────────
// Patient — Belongs to a Hospital
// ─────────────────────────────────────────────
class Patient {
  final String id;
  final String hospitalId;
  final String name;
  final String email;
  final String phone;
  final DateTime dateOfBirth;
  final String gender;
  final String bloodGroup;
  final String address;
  final String emergencyContact;
  final String allergies;
  final String medicalHistory;
  final String insuranceNumber;
  final String? createdById;
  final String? createdByName;

  Patient({
    required this.id,
    required this.hospitalId,
    required this.name,
    required this.email,
    required this.phone,
    required this.dateOfBirth,
    required this.gender,
    required this.bloodGroup,
    required this.address,
    required this.emergencyContact,
    this.allergies = '',
    this.medicalHistory = '',
    this.insuranceNumber = '',
    this.createdById,
    this.createdByName,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'] as String,
      hospitalId: (json['hospital_id'] ?? '') as String,
      name: (json['name'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      phone: (json['phone'] ?? '') as String,
      dateOfBirth: DateTime.parse(json['date_of_birth'] as String),
      gender: json['gender'] as String,
      bloodGroup: (json['blood_group'] ?? '') as String,
      address: (json['address'] ?? '') as String,
      emergencyContact: (json['emergency_contact'] ?? '') as String,
      allergies: (json['allergies'] ?? '') as String,
      medicalHistory: (json['medical_history'] ?? '') as String,
      insuranceNumber: (json['insurance_number'] ?? '') as String,
      createdById: json['created_by_id'] as String?,
      createdByName: json['created_by_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hospital_id': hospitalId,
      'name': name,
      'email': email,
      'phone': phone,
      'date_of_birth': dateOfBirth.toIso8601String().substring(0, 10),
      'gender': gender,
      'blood_group': bloodGroup,
      'address': address,
      'emergency_contact': emergencyContact,
      'allergies': allergies,
      'medical_history': medicalHistory,
      'insurance_number': insuranceNumber,
      'created_by_id': createdById,
      'created_by_name': createdByName,
    };
  }

  Patient copyWith({
    String? id,
    String? hospitalId,
    String? name,
    String? email,
    String? phone,
    DateTime? dateOfBirth,
    String? gender,
    String? bloodGroup,
    String? address,
    String? emergencyContact,
    String? allergies,
    String? medicalHistory,
    String? insuranceNumber,
    String? createdById,
    String? createdByName,
  }) {
    return Patient(
      id: id ?? this.id,
      hospitalId: hospitalId ?? this.hospitalId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      address: address ?? this.address,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      allergies: allergies ?? this.allergies,
      medicalHistory: medicalHistory ?? this.medicalHistory,
      insuranceNumber: insuranceNumber ?? this.insuranceNumber,
      createdById: createdById ?? this.createdById,
      createdByName: createdByName ?? this.createdByName,
    );
  }
}

// ─────────────────────────────────────────────
// Appointment
// ─────────────────────────────────────────────
enum AppointmentStatus { pending, approved, completed, cancelled }

class Appointment {
  final String id;
  final String hospitalId;
  final String patientId;
  final String doctorId;
  final DateTime appointmentDate;
  final String timeSlot;
  final AppointmentStatus status;
  final String notes;

  // Joined display fields
  final String? patientName;
  final String? doctorName;
  final String? departmentName;

  Appointment({
    required this.id,
    required this.hospitalId,
    required this.patientId,
    required this.doctorId,
    required this.appointmentDate,
    required this.timeSlot,
    required this.status,
    required this.notes,
    this.patientName,
    this.doctorName,
    this.departmentName,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] as String,
      hospitalId: (json['hospital_id'] ?? '') as String,
      patientId: json['patient_id'] as String,
      doctorId: json['doctor_id'] as String,
      appointmentDate: DateTime.parse(json['appointment_date'] as String),
      timeSlot: json['time_slot'] as String,
      status: AppointmentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => AppointmentStatus.pending,
      ),
      notes: (json['notes'] ?? '') as String,
      patientName: json['patient_name'] as String?,
      doctorName: json['doctor_name'] as String?,
      departmentName: json['department_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hospital_id': hospitalId,
      'patient_id': patientId,
      'doctor_id': doctorId,
      'appointment_date': appointmentDate.toIso8601String().substring(0, 10),
      'time_slot': timeSlot,
      'status': status.name,
      'notes': notes,
    };
  }

  Appointment copyWith({
    String? id,
    String? hospitalId,
    String? patientId,
    String? doctorId,
    DateTime? appointmentDate,
    String? timeSlot,
    AppointmentStatus? status,
    String? notes,
    String? patientName,
    String? doctorName,
    String? departmentName,
  }) {
    return Appointment(
      id: id ?? this.id,
      hospitalId: hospitalId ?? this.hospitalId,
      patientId: patientId ?? this.patientId,
      doctorId: doctorId ?? this.doctorId,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      timeSlot: timeSlot ?? this.timeSlot,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      patientName: patientName ?? this.patientName,
      doctorName: doctorName ?? this.doctorName,
      departmentName: departmentName ?? this.departmentName,
    );
  }
}

// ─────────────────────────────────────────────
// Treatment (Medical Record)
// ─────────────────────────────────────────────
class Treatment {
  final String id;
  final String hospitalId;
  final String? appointmentId;
  final String patientId;
  final String doctorId;
  final String diagnosis;
  final String treatmentPlan;
  final String notes;
  final DateTime createdAt;

  // Joined display fields
  final String? patientName;
  final String? doctorName;

  Treatment({
    required this.id,
    required this.hospitalId,
    this.appointmentId,
    required this.patientId,
    required this.doctorId,
    required this.diagnosis,
    required this.treatmentPlan,
    required this.notes,
    required this.createdAt,
    this.patientName,
    this.doctorName,
  });

  factory Treatment.fromJson(Map<String, dynamic> json) {
    return Treatment(
      id: json['id'] as String,
      hospitalId: (json['hospital_id'] ?? '') as String,
      appointmentId: json['appointment_id'] as String?,
      patientId: json['patient_id'] as String,
      doctorId: json['doctor_id'] as String,
      diagnosis: json['diagnosis'] as String,
      treatmentPlan: json['treatment_plan'] as String,
      notes: (json['notes'] ?? '') as String,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      patientName: json['patient_name'] as String?,
      doctorName: json['doctor_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hospital_id': hospitalId,
      'appointment_id': appointmentId,
      'patient_id': patientId,
      'doctor_id': doctorId,
      'diagnosis': diagnosis,
      'treatment_plan': treatmentPlan,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

// ─────────────────────────────────────────────
// Prescription
// ─────────────────────────────────────────────
class Prescription {
  final String id;
  final String hospitalId;
  final String? treatmentId;
  final String patientId;
  final String doctorId;
  final String medicationName;
  final String dosage;
  final String frequency;
  final String duration;
  final String instructions;
  final DateTime createdAt;

  // Joined fields
  final String? patientName;
  final String? doctorName;

  Prescription({
    required this.id,
    required this.hospitalId,
    this.treatmentId,
    required this.patientId,
    required this.doctorId,
    required this.medicationName,
    required this.dosage,
    required this.frequency,
    required this.duration,
    required this.instructions,
    required this.createdAt,
    this.patientName,
    this.doctorName,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    return Prescription(
      id: json['id'] as String,
      hospitalId: (json['hospital_id'] ?? '') as String,
      treatmentId: json['treatment_id'] as String?,
      patientId: json['patient_id'] as String,
      doctorId: json['doctor_id'] as String,
      medicationName: json['medication_name'] as String,
      dosage: json['dosage'] as String,
      frequency: json['frequency'] as String,
      duration: json['duration'] as String,
      instructions: (json['instructions'] ?? '') as String,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      patientName: json['patient_name'] as String?,
      doctorName: json['doctor_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hospital_id': hospitalId,
      'treatment_id': treatmentId,
      'patient_id': patientId,
      'doctor_id': doctorId,
      'medication_name': medicationName,
      'dosage': dosage,
      'frequency': frequency,
      'duration': duration,
      'instructions': instructions,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

// ─────────────────────────────────────────────
// Billing
// ─────────────────────────────────────────────
class BillingItem {
  final String item;
  final double cost;

  BillingItem({required this.item, required this.cost});

  factory BillingItem.fromJson(Map<String, dynamic> json) {
    return BillingItem(
      item: json['item'] as String,
      cost: (json['cost'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {'item': item, 'cost': cost};
}

class Billing {
  final String id;
  final String hospitalId;
  final String? appointmentId;
  final String patientId;
  final double totalAmount;
  final double discount;
  final double netAmount;
  final String paymentStatus; // paid, unpaid
  final String? paymentMethod; // Cash, Card, Transfer
  final List<BillingItem> billingItems;
  final DateTime createdAt;

  // Joined fields
  final String? patientName;
  final String? doctorId;
  final String? doctorName;

  Billing({
    required this.id,
    required this.hospitalId,
    this.appointmentId,
    required this.patientId,
    required this.totalAmount,
    required this.discount,
    required this.netAmount,
    required this.paymentStatus,
    this.paymentMethod,
    required this.billingItems,
    required this.createdAt,
    this.patientName,
    this.doctorId,
    this.doctorName,
  });

  Billing copyWith({
    String? id,
    String? hospitalId,
    String? appointmentId,
    String? patientId,
    double? totalAmount,
    double? discount,
    double? netAmount,
    String? paymentStatus,
    String? paymentMethod,
    List<BillingItem>? billingItems,
    DateTime? createdAt,
    String? patientName,
    String? doctorId,
    String? doctorName,
  }) {
    return Billing(
      id: id ?? this.id,
      hospitalId: hospitalId ?? this.hospitalId,
      appointmentId: appointmentId ?? this.appointmentId,
      patientId: patientId ?? this.patientId,
      totalAmount: totalAmount ?? this.totalAmount,
      discount: discount ?? this.discount,
      netAmount: netAmount ?? this.netAmount,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      billingItems: billingItems ?? this.billingItems,
      createdAt: createdAt ?? this.createdAt,
      patientName: patientName ?? this.patientName,
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
    );
  }

  factory Billing.fromJson(Map<String, dynamic> json) {
    var itemsList = <BillingItem>[];
    if (json['billing_items'] != null) {
      List itemsJson = [];
      if (json['billing_items'] is String) {
        itemsJson = jsonDecode(json['billing_items']) as List;
      } else {
        itemsJson = json['billing_items'] as List;
      }
      itemsList = itemsJson.map((i) => BillingItem.fromJson(i as Map<String, dynamic>)).toList();
    }

    return Billing(
      id: json['id'] as String,
      hospitalId: (json['hospital_id'] ?? '') as String,
      appointmentId: json['appointment_id'] as String?,
      patientId: json['patient_id'] as String,
      totalAmount: (json['total_amount'] as num).toDouble(),
      discount: (json['discount'] as num? ?? 0.00).toDouble(),
      netAmount: (json['net_amount'] as num).toDouble(),
      paymentStatus: json['payment_status'] as String,
      paymentMethod: json['payment_method'] as String?,
      billingItems: itemsList,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      patientName: json['patient_name'] as String?,
      doctorId: json['doctor_id'] as String?,
      doctorName: json['doctor_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hospital_id': hospitalId,
      'appointment_id': appointmentId,
      'patient_id': patientId,
      'total_amount': totalAmount,
      'discount': discount,
      'net_amount': netAmount,
      'payment_status': paymentStatus,
      'payment_method': paymentMethod,
      'billing_items': billingItems.map((e) => e.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'doctor_id': doctorId,
      'doctor_name': doctorName,
    };
  }
}
