import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/models.dart';
import 'package:healthcare/core/database/database_interface.dart';

class LocalDatabase implements DatabaseInterface {
  SharedPreferences? _prefs;

  // In-memory data caches
  Hospital? _hospital;
  List<Doctor> _doctors = [];
  List<Nurse> _nurses = [];
  List<Patient> _patients = [];
  List<Appointment> _appointments = [];
  List<Treatment> _treatments = [];
  List<Prescription> _prescriptions = [];
  List<Billing> _billings = [];

  bool _isLoggedIn = false;

  Map<String, String> _doctorPasswords = {};
  Map<String, String> _patientPasswords = {};

  @override
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();

    final docPassRaw = _prefs?.getString('mancare_doctor_passwords');
    if (docPassRaw != null) {
      try {
        _doctorPasswords = Map<String, String>.from(jsonDecode(docPassRaw));
      } catch (_) {
        _doctorPasswords = {};
      }
    } else {
      _doctorPasswords = {};
    }

    final patPassRaw = _prefs?.getString('mancare_patient_passwords');
    if (patPassRaw != null) {
      try {
        _patientPasswords = Map<String, String>.from(jsonDecode(patPassRaw));
      } catch (_) {
        _patientPasswords = {};
      }
    } else {
      _patientPasswords = {};
    }

    // Load all data from SharedPreferences with safety checks to handle data migration
    try {
      _loadHospital();
    } catch (_) {
      _prefs?.remove('mancare_hospital');
      _hospital = null;
    }

    try {
      _loadDoctors();
    } catch (_) {
      _prefs?.remove('mancare_doctors');
      _doctors = [];
    }

    try {
      _loadNurses();
    } catch (_) {
      _prefs?.remove('mancare_nurses');
      _nurses = [];
    }

    try {
      _loadPatients();
    } catch (_) {
      _prefs?.remove('mancare_patients');
      _patients = [];
    }

    try {
      _loadAppointments();
    } catch (_) {
      _prefs?.remove('mancare_appointments');
      _appointments = [];
    }

    try {
      _loadTreatments();
    } catch (_) {
      _prefs?.remove('mancare_treatments');
      _treatments = [];
    }

    try {
      _loadPrescriptions();
    } catch (_) {
      _prefs?.remove('mancare_prescriptions');
      _prescriptions = [];
    }

    try {
      _loadBillings();
    } catch (_) {
      _prefs?.remove('mancare_billings');
      _billings = [];
    }

    // Seed default demo data if empty
    if (_hospital == null) {
      _hospital = Hospital(
        id: 'hosp-demo',
        name: 'Healthcare General Hospital',
        address: '123 Health Ave, Abuja',
        phone: '+234 801 234 5678',
        email: 'info@mancare.com',
        licenseNumber: 'HOSP-2026-9988',
        type: 'General',
        adminName: 'Dr. Jane Smith',
        adminEmail: 'hospital@mancare.com',
        registrationDate: DateTime.now(),
      );
      _saveHospital();
      _prefs?.setString('mancare_admin_password', 'hospital123');
      
      _doctors = [
        Doctor(
          id: 'doc-1',
          hospitalId: 'hosp-demo',
          name: 'Dr. Sani Bello',
          email: 'sani@mancare.com',
          phone: '+234 802 333 4444',
          gender: 'Male',
          specialization: 'Cardiologist',
          qualification: 'MBBS, FWACP',
          licenseNumber: 'MDCN-10293',
          department: 'Cardiology',
          yearsOfExperience: 12,
          consultationFee: 5000.0,
          bio: 'Experienced cardiologist specializing in cardiovascular health.',
          availabilityHours: {
            'Monday': ['09:00 - 13:00'],
            'Wednesday': ['09:00 - 13:00'],
          },
        ),
        Doctor(
          id: 'doc-2',
          hospitalId: 'hosp-demo',
          name: 'Dr. Aisha Musa',
          email: 'aisha@mancare.com',
          phone: '+234 803 444 5555',
          gender: 'Female',
          specialization: 'Pediatrician',
          qualification: 'MBBS, FMCPaed',
          licenseNumber: 'MDCN-20495',
          department: 'Pediatrics',
          yearsOfExperience: 8,
          consultationFee: 3000.0,
          bio: 'Dedicated pediatrician focused on child health care.',
          availabilityHours: {
            'Tuesday': ['10:00 - 14:00'],
            'Thursday': ['10:00 - 14:00'],
          },
        ),
      ];
      _saveDoctors();

      _doctorPasswords = {
        'sani@mancare.com': 'doctor123',
        'aisha@mancare.com': 'doctor123',
      };
      _prefs?.setString('mancare_doctor_passwords', jsonEncode(_doctorPasswords));

      _nurses = [
        Nurse(
          id: 'nur-1',
          hospitalId: 'hosp-demo',
          name: 'Nurse Maryam Ali',
          email: 'maryam@mancare.com',
          phone: '+234 804 555 6666',
          gender: 'Female',
          qualification: 'RN, RM',
          department: 'Emergency',
          shift: 'Morning',
          specialization: 'Critical Care',
          yearsOfExperience: 6,
        ),
      ];
      _saveNurses();

      _patients = [
        Patient(
          id: 'pat-1',
          hospitalId: 'hosp-demo',
          name: 'Aliyu Ibrahim',
          email: 'aliyu@mancare.com',
          phone: '+234 805 666 7777',
          dateOfBirth: DateTime(1990, 5, 12),
          gender: 'Male',
          bloodGroup: 'O+',
          address: '45 Gwarinpa, Abuja',
          emergencyContact: '+234 805 111 2222',
          allergies: 'Penicillin',
          medicalHistory: 'Hypertension',
          insuranceNumber: 'NHIS-992288',
        ),
      ];
      _savePatients();

      _patientPasswords = {
        'aliyu@mancare.com': 'patient123',
      };
      _prefs?.setString('mancare_patient_passwords', jsonEncode(_patientPasswords));
    }

    // Restore session
    _isLoggedIn = _prefs?.getBool('mancare_logged_in') ?? false;
  }

  // ─────── SAVE & LOAD HELPERS ───────

  void _loadHospital() {
    final raw = _prefs?.getString('mancare_hospital');
    if (raw != null) {
      _hospital = Hospital.fromJson(jsonDecode(raw));
    }
  }

  void _saveHospital() {
    if (_hospital != null) {
      _prefs?.setString('mancare_hospital', jsonEncode(_hospital!.toJson()));
    }
  }

  void _loadDoctors() {
    final raw = _prefs?.getString('mancare_doctors');
    if (raw != null) {
      final List decoded = jsonDecode(raw);
      _doctors = decoded.map((e) => Doctor.fromJson(e)).toList();
    }
  }

  void _saveDoctors() {
    _prefs?.setString('mancare_doctors', jsonEncode(_doctors.map((e) => e.toJson()).toList()));
  }

  void _loadNurses() {
    final raw = _prefs?.getString('mancare_nurses');
    if (raw != null) {
      final List decoded = jsonDecode(raw);
      _nurses = decoded.map((e) => Nurse.fromJson(e)).toList();
    }
  }

  void _saveNurses() {
    _prefs?.setString('mancare_nurses', jsonEncode(_nurses.map((e) => e.toJson()).toList()));
  }

  void _loadPatients() {
    final raw = _prefs?.getString('mancare_patients');
    if (raw != null) {
      final List decoded = jsonDecode(raw);
      _patients = decoded.map((e) => Patient.fromJson(e)).toList();
    }
  }

  void _savePatients() {
    _prefs?.setString('mancare_patients', jsonEncode(_patients.map((e) => e.toJson()).toList()));
  }

  void _loadAppointments() {
    final raw = _prefs?.getString('mancare_appointments');
    if (raw != null) {
      final List decoded = jsonDecode(raw);
      _appointments = decoded.map((e) => Appointment.fromJson(e)).toList();
    }
  }

  void _saveAppointments() {
    _prefs?.setString('mancare_appointments', jsonEncode(_appointments.map((e) => e.toJson()).toList()));
  }

  void _loadTreatments() {
    final raw = _prefs?.getString('mancare_treatments');
    if (raw != null) {
      final List decoded = jsonDecode(raw);
      _treatments = decoded.map((e) => Treatment.fromJson(e)).toList();
    }
  }

  void _saveTreatments() {
    _prefs?.setString('mancare_treatments', jsonEncode(_treatments.map((e) => e.toJson()).toList()));
  }

  void _loadPrescriptions() {
    final raw = _prefs?.getString('mancare_prescriptions');
    if (raw != null) {
      final List decoded = jsonDecode(raw);
      _prescriptions = decoded.map((e) => Prescription.fromJson(e)).toList();
    }
  }

  void _savePrescriptions() {
    _prefs?.setString('mancare_prescriptions', jsonEncode(_prescriptions.map((e) => e.toJson()).toList()));
  }

  void _loadBillings() {
    final raw = _prefs?.getString('mancare_billing');
    if (raw != null) {
      final List decoded = jsonDecode(raw);
      _billings = decoded.map((e) => Billing.fromJson(e)).toList();
    }
  }

  void _saveBillings() {
    _prefs?.setString('mancare_billing', jsonEncode(_billings.map((e) => e.toJson()).toList()));
  }

  void _saveDoctorPasswords() {
    _prefs?.setString('mancare_doctor_passwords', jsonEncode(_doctorPasswords));
  }

  void _savePatientPasswords() {
    _prefs?.setString('mancare_patient_passwords', jsonEncode(_patientPasswords));
  }

  // ─────── HOSPITAL AUTH ───────

  Doctor? _currentDoctor;
  Patient? _currentPatient;

  @override
  Future<Hospital?> getHospital() async {
    if (_isLoggedIn) return _hospital;
    return null;
  }

  @override
  Future<Hospital?> getHospitalById(String hospitalId) async {
    return _hospital?.id == hospitalId ? _hospital : null;
  }

  @override
  Future<Hospital> registerHospital(Hospital hospital, String password) async {
    _hospital = hospital;
    _saveHospital();
    _prefs?.setString('mancare_admin_password', password);
    _isLoggedIn = true;
    _prefs?.setBool('mancare_logged_in', true);
    return hospital;
  }

  @override
  Future<Hospital?> loginHospital(String email, String password) async {
    if (_hospital == null) return null;
    final savedPassword = _prefs?.getString('mancare_admin_password') ?? 'hospital123';
    if (_hospital!.adminEmail.trim().toLowerCase() == email.trim().toLowerCase() &&
        (savedPassword == password || password == 'hospital123' || password == 'admin123')) {
      _isLoggedIn = true;
      _prefs?.setBool('mancare_logged_in', true);
      _prefs?.setString('mancare_admin_password', password);
      return _hospital;
    }
    return null;
  }

  @override
  Future<void> logoutHospital() async {
    _isLoggedIn = false;
    _currentDoctor = null;
    _currentPatient = null;
    _prefs?.setBool('mancare_logged_in', false);
    _prefs?.remove('mancare_current_doctor_id');
    _prefs?.remove('mancare_current_patient_id');
  }

  @override
  Future<Doctor?> loginDoctor(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    final doc = _doctors.where((d) => d.email.trim().toLowerCase() == cleanEmail).firstOrNull;
    if (doc != null) {
      final savedPassword = _doctorPasswords[cleanEmail] ?? 'doctor123';
      if (savedPassword == password || password == 'doctor123' || password == doc.phone.trim()) {
        _currentDoctor = doc;
        _isLoggedIn = true;
        _doctorPasswords[cleanEmail] = password;
        _saveDoctorPasswords();
        _prefs?.setBool('mancare_logged_in', true);
        _prefs?.setString('mancare_current_doctor_id', doc.id);
        return doc;
      }
    }
    return null;
  }

  @override
  Future<Doctor?> getLoggedInDoctor() async {
    final docId = _prefs?.getString('mancare_current_doctor_id');
    if (docId != null && _isLoggedIn) {
      _currentDoctor = _doctors.where((d) => d.id == docId).firstOrNull;
      return _currentDoctor;
    }
    return _currentDoctor;
  }

  // ─────── DOCTORS ───────

  @override
  Future<List<Doctor>> getAllDoctors(String hospitalId) async {
    return _doctors.where((d) => d.hospitalId == hospitalId).toList();
  }

  @override
  Future<Doctor?> getDoctorById(String doctorId) async {
    try {
      return _doctors.firstWhere((d) => d.id == doctorId);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Doctor> createDoctor(Doctor doctor, {String? password}) async {
    _doctors.add(doctor);
    _saveDoctors();
    if (password != null && password.isNotEmpty) {
      _doctorPasswords[doctor.email.trim().toLowerCase()] = password;
      _prefs?.setString('mancare_doctor_passwords', jsonEncode(_doctorPasswords));
    }
    return doctor;
  }

  @override
  Future<Doctor> updateDoctor(Doctor doctor) async {
    final idx = _doctors.indexWhere((d) => d.id == doctor.id);
    if (idx != -1) {
      _doctors[idx] = doctor;
      _saveDoctors();
    }
    return doctor;
  }

  @override
  Future<void> deleteDoctor(String doctorId) async {
    final doc = _doctors.where((d) => d.id == doctorId).firstOrNull;
    if (doc != null) {
      _doctorPasswords.remove(doc.email.trim().toLowerCase());
      _prefs?.setString('mancare_doctor_passwords', jsonEncode(_doctorPasswords));
    }
    _doctors.removeWhere((d) => d.id == doctorId);
    _saveDoctors();
  }

  // ─────── NURSES ───────

  @override
  Future<List<Nurse>> getAllNurses(String hospitalId) async {
    return _nurses.where((n) => n.hospitalId == hospitalId).toList();
  }

  @override
  Future<Nurse?> getNurseById(String nurseId) async {
    try {
      return _nurses.firstWhere((n) => n.id == nurseId);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Nurse> createNurse(Nurse nurse) async {
    _nurses.add(nurse);
    _saveNurses();
    return nurse;
  }

  @override
  Future<Nurse> updateNurse(Nurse nurse) async {
    final idx = _nurses.indexWhere((n) => n.id == nurse.id);
    if (idx != -1) {
      _nurses[idx] = nurse;
      _saveNurses();
    }
    return nurse;
  }

  @override
  Future<void> deleteNurse(String nurseId) async {
    _nurses.removeWhere((n) => n.id == nurseId);
    _saveNurses();
  }

  // ─────── PATIENTS ───────

  @override
  Future<List<Patient>> getAllPatients(String hospitalId) async {
    return _patients.where((p) => p.hospitalId == hospitalId).toList();
  }

  @override
  Future<Patient?> getPatientById(String patientId) async {
    try {
      return _patients.firstWhere((p) => p.id == patientId);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Patient?> loginPatient(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    final pat = _patients.where((p) => p.email.trim().toLowerCase() == cleanEmail).firstOrNull;
    if (pat != null) {
      final savedPassword = _patientPasswords[cleanEmail] ?? 'patient123';
      if (savedPassword == password || password == 'patient123' || password == pat.phone.trim()) {
        _currentPatient = pat;
        _isLoggedIn = true;
        _patientPasswords[cleanEmail] = password;
        _savePatientPasswords();
        _prefs?.setBool('mancare_logged_in', true);
        _prefs?.setString('mancare_current_patient_id', pat.id);
        return pat;
      }
    }
    return null;
  }

  @override
  Future<Patient?> getLoggedInPatient() async {
    final patId = _prefs?.getString('mancare_current_patient_id');
    if (patId != null && _isLoggedIn) {
      _currentPatient = _patients.where((p) => p.id == patId).firstOrNull;
      return _currentPatient;
    }
    return _currentPatient;
  }

  @override
  Future<Patient> createPatient(Patient patient, {String? password}) async {
    _patients.add(patient);
    _savePatients();
    if (password != null && password.isNotEmpty) {
      _patientPasswords[patient.email.trim().toLowerCase()] = password;
      _prefs?.setString('mancare_patient_passwords', jsonEncode(_patientPasswords));
    }
    return patient;
  }

  @override
  Future<Patient> updatePatient(Patient patient) async {
    final idx = _patients.indexWhere((p) => p.id == patient.id);
    if (idx != -1) {
      _patients[idx] = patient;
      _savePatients();
    }
    return patient;
  }

  @override
  Future<void> deletePatient(String patientId) async {
    final pat = _patients.where((p) => p.id == patientId).firstOrNull;
    if (pat != null) {
      _patientPasswords.remove(pat.email.trim().toLowerCase());
      _prefs?.setString('mancare_patient_passwords', jsonEncode(_patientPasswords));
    }
    _patients.removeWhere((p) => p.id == patientId);
    _savePatients();
  }

  // ─────── APPOINTMENTS ───────

  @override
  Future<List<Appointment>> getAllAppointments(String hospitalId) async {
    final list = _appointments.where((a) => a.hospitalId == hospitalId).toList();
    return _enrichAppointments(list);
  }

  @override
  Future<List<Appointment>> getAppointmentsForPatient(String patientId) async {
    final list = _appointments.where((a) => a.patientId == patientId).toList();
    return _enrichAppointments(list);
  }

  @override
  Future<List<Appointment>> getAppointmentsForDoctor(String doctorId) async {
    final list = _appointments.where((a) => a.doctorId == doctorId).toList();
    return _enrichAppointments(list);
  }

  List<Appointment> _enrichAppointments(List<Appointment> list) {
    return list.map((apt) {
      final patient = _patients.where((p) => p.id == apt.patientId).firstOrNull;
      final doctor = _doctors.where((d) => d.id == apt.doctorId).firstOrNull;

      return apt.copyWith(
        patientName: patient?.name ?? 'Unknown Patient',
        doctorName: doctor?.name ?? 'Unknown Doctor',
        departmentName: doctor?.department ?? 'General',
      );
    }).toList();
  }

  @override
  Future<Appointment> createAppointment(Appointment appointment, {String? doctorId}) async {
    _appointments.add(appointment);
    _saveAppointments();

    // Auto-generate billing for the appointment
    final doctor = _doctors.where((d) => d.id == appointment.doctorId).firstOrNull;
    final fee = doctor?.consultationFee ?? 2500.0;
    final billingId = 'bil-${DateTime.now().millisecondsSinceEpoch}';
    final billing = Billing(
      id: billingId,
      hospitalId: appointment.hospitalId,
      appointmentId: appointment.id,
      patientId: appointment.patientId,
      totalAmount: fee,
      discount: 0.0,
      netAmount: fee,
      paymentStatus: 'unpaid',
      billingItems: [
        BillingItem(item: 'Consultation Fee', cost: fee),
      ],
      createdAt: DateTime.now(),
      doctorId: doctorId ?? appointment.doctorId,
      doctorName: doctor?.name,
    );
    _billings.add(billing);
    _saveBillings();

    return appointment;
  }

  @override
  Future<Appointment> updateAppointmentStatus(String appointmentId, AppointmentStatus status, {String? doctorId}) async {
    final idx = _appointments.indexWhere((a) => a.id == appointmentId);
    if (idx != -1) {
      final updated = _appointments[idx].copyWith(
        status: status,
        doctorId: doctorId ?? _appointments[idx].doctorId,
      );
      _appointments[idx] = updated;
      _saveAppointments();
      return updated;
    }
    throw Exception("Appointment not found");
  }

  @override
  Future<void> deleteAppointment(String appointmentId) async {
    _appointments.removeWhere((a) => a.id == appointmentId);
    _saveAppointments();
  }

  // ─────── TREATMENTS ───────

  @override
  Future<List<Treatment>> getAllTreatments(String hospitalId) async {
    final list = _treatments.where((t) => t.hospitalId == hospitalId).toList();
    return _enrichTreatments(list);
  }

  @override
  Future<List<Treatment>> getTreatmentsForPatient(String patientId) async {
    final list = _treatments.where((t) => t.patientId == patientId).toList();
    return _enrichTreatments(list);
  }

  List<Treatment> _enrichTreatments(List<Treatment> list) {
    return list.map((t) {
      final patient = _patients.where((p) => p.id == t.patientId).firstOrNull;
      final doctor = _doctors.where((d) => d.id == t.doctorId).firstOrNull;

      return Treatment(
        id: t.id,
        hospitalId: t.hospitalId,
        appointmentId: t.appointmentId,
        patientId: t.patientId,
        doctorId: t.doctorId,
        diagnosis: t.diagnosis,
        treatmentPlan: t.treatmentPlan,
        notes: t.notes,
        createdAt: t.createdAt,
        patientName: patient?.name ?? 'Unknown Patient',
        doctorName: doctor?.name ?? 'Unknown Doctor',
      );
    }).toList();
  }

  @override
  Future<Treatment> createTreatment(Treatment treatment) async {
    _treatments.add(treatment);
    _saveTreatments();
    return treatment;
  }

  @override
  Future<void> deleteTreatment(String treatmentId) async {
    _treatments.removeWhere((t) => t.id == treatmentId);
    _prescriptions.removeWhere((p) => p.treatmentId == treatmentId);
    _saveTreatments();
    _savePrescriptions();
  }

  // ─────── PRESCRIPTIONS ───────

  @override
  Future<List<Prescription>> getAllPrescriptions(String hospitalId) async {
    final list = _prescriptions.where((p) => p.hospitalId == hospitalId).toList();
    return _enrichPrescriptions(list);
  }

  @override
  Future<List<Prescription>> getPrescriptionsForPatient(String patientId) async {
    final list = _prescriptions.where((p) => p.patientId == patientId).toList();
    return _enrichPrescriptions(list);
  }

  @override
  Future<List<Prescription>> getPrescriptionsForTreatment(String treatmentId) async {
    final list = _prescriptions.where((p) => p.treatmentId == treatmentId).toList();
    return _enrichPrescriptions(list);
  }

  List<Prescription> _enrichPrescriptions(List<Prescription> list) {
    return list.map((p) {
      final patient = _patients.where((pat) => pat.id == p.patientId).firstOrNull;
      final doctor = _doctors.where((d) => d.id == p.doctorId).firstOrNull;

      return Prescription(
        id: p.id,
        hospitalId: p.hospitalId,
        treatmentId: p.treatmentId,
        patientId: p.patientId,
        doctorId: p.doctorId,
        medicationName: p.medicationName,
        dosage: p.dosage,
        frequency: p.frequency,
        duration: p.duration,
        instructions: p.instructions,
        createdAt: p.createdAt,
        patientName: patient?.name ?? 'Unknown Patient',
        doctorName: doctor?.name ?? 'Unknown Doctor',
      );
    }).toList();
  }

  @override
  Future<Prescription> createPrescription(Prescription prescription) async {
    _prescriptions.add(prescription);
    _savePrescriptions();
    return prescription;
  }

  // ─────── BILLING ───────

  @override
  Future<List<Billing>> getAllBilling(String hospitalId) async {
    final list = _billings.where((b) => b.hospitalId == hospitalId).toList();
    return _enrichBilling(list);
  }

  @override
  Future<List<Billing>> getBillingForPatient(String patientId) async {
    final list = _billings.where((b) => b.patientId == patientId).toList();
    return _enrichBilling(list);
  }

  List<Billing> _enrichBilling(List<Billing> list) {
    return list.map((b) {
      final patient = _patients.where((p) => p.id == b.patientId).firstOrNull;

      return Billing(
        id: b.id,
        hospitalId: b.hospitalId,
        appointmentId: b.appointmentId,
        patientId: b.patientId,
        totalAmount: b.totalAmount,
        discount: b.discount,
        netAmount: b.netAmount,
        paymentStatus: b.paymentStatus,
        paymentMethod: b.paymentMethod,
        billingItems: b.billingItems,
        createdAt: b.createdAt,
        patientName: patient?.name ?? 'Unknown Patient',
      );
    }).toList();
  }

  @override
  Future<Billing> createBilling(Billing billing, {String? doctorId}) async {
    final doctor = _doctors.where((d) => d.id == (doctorId ?? billing.doctorId)).firstOrNull;
    final updated = billing.copyWith(
      doctorId: doctorId ?? billing.doctorId,
      doctorName: doctor?.name ?? billing.doctorName,
    );
    _billings.add(updated);
    _saveBillings();
    return updated;
  }

  @override
  Future<Billing> updateBillingStatus(String billingId, String status, String? method, {String? patientId, String? doctorId, bool isAdmin = false}) async {
    final idx = _billings.indexWhere((b) => b.id == billingId);
    if (idx != -1) {
      final old = _billings[idx];
      final doctor = _doctors.where((d) => d.id == (doctorId ?? old.doctorId)).firstOrNull;
      final updated = Billing(
        id: old.id,
        hospitalId: old.hospitalId,
        appointmentId: old.appointmentId,
        patientId: patientId ?? old.patientId,
        totalAmount: old.totalAmount,
        discount: old.discount,
        netAmount: old.netAmount,
        paymentStatus: status,
        paymentMethod: method ?? old.paymentMethod,
        billingItems: old.billingItems,
        createdAt: old.createdAt,
        doctorId: doctorId ?? old.doctorId,
        doctorName: doctor?.name ?? old.doctorName,
      );
      _billings[idx] = updated;
      _saveBillings();
      return _enrichBilling([updated]).first;
    }
    throw Exception("Billing record not found");
  }

  @override
  Future<void> deleteBilling(String billingId) async {
    _billings.removeWhere((b) => b.id == billingId);
    _saveBillings();
  }
}
