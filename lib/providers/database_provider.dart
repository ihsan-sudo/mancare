import 'package:flutter/material.dart';
import '../core/database/database_service.dart';
import '../models/models.dart';

class DatabaseProvider extends ChangeNotifier {
  List<Doctor> _doctors = [];
  List<Nurse> _nurses = [];
  List<Patient> _patients = [];
  List<Appointment> _appointments = [];
  List<Treatment> _treatments = [];
  List<Prescription> _prescriptions = [];
  List<Billing> _billings = [];

  bool _isLoading = false;
  String? _errorMessage;

  List<Doctor> get doctors => _doctors;
  List<Nurse> get nurses => _nurses;
  List<Patient> get patients => _patients;
  List<Appointment> get appointments => _appointments;
  List<Treatment> get treatments => _treatments;
  List<Prescription> get prescriptions => _prescriptions;
  List<Billing> get billings => _billings;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Refresh all data for a specific hospital
  Future<void> refreshAllData(String hospitalId) async {
    if (hospitalId.isEmpty) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        DatabaseService.instance.db.getAllDoctors(hospitalId),
        DatabaseService.instance.db.getAllNurses(hospitalId),
        DatabaseService.instance.db.getAllPatients(hospitalId),
        DatabaseService.instance.db.getAllAppointments(hospitalId),
        DatabaseService.instance.db.getAllTreatments(hospitalId),
        DatabaseService.instance.db.getAllPrescriptions(hospitalId),
        DatabaseService.instance.db.getAllBilling(hospitalId),
      ]);
      _doctors = results[0] as List<Doctor>;
      _nurses = results[1] as List<Nurse>;
      _patients = results[2] as List<Patient>;
      _appointments = results[3] as List<Appointment>;
      _treatments = results[4] as List<Treatment>;
      _prescriptions = results[5] as List<Prescription>;
      _billings = results[6] as List<Billing>;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Doctor CRUD ---
  Future<bool> createDoctor(Doctor doctor, {String? password}) async {
    try {
      final newDoctor = await DatabaseService.instance.db.createDoctor(doctor, password: password);
      _doctors.add(newDoctor);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> updateDoctor(Doctor doctor) async {
    try {
      final updated = await DatabaseService.instance.db.updateDoctor(doctor);
      final idx = _doctors.indexWhere((d) => d.id == doctor.id);
      if (idx != -1) {
        _doctors[idx] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> deleteDoctor(String doctorId) async {
    try {
      await DatabaseService.instance.db.deleteDoctor(doctorId);
      _doctors.removeWhere((d) => d.id == doctorId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // --- Nurse CRUD ---
  Future<bool> createNurse(Nurse nurse) async {
    try {
      final newNurse = await DatabaseService.instance.db.createNurse(nurse);
      _nurses.add(newNurse);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> updateNurse(Nurse nurse) async {
    try {
      final updated = await DatabaseService.instance.db.updateNurse(nurse);
      final idx = _nurses.indexWhere((n) => n.id == nurse.id);
      if (idx != -1) {
        _nurses[idx] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> deleteNurse(String nurseId) async {
    try {
      await DatabaseService.instance.db.deleteNurse(nurseId);
      _nurses.removeWhere((n) => n.id == nurseId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // --- Patient CRUD ---
  Future<bool> createPatient(Patient patient, {String? password}) async {
    try {
      final newPatient = await DatabaseService.instance.db.createPatient(patient, password: password);
      _patients.add(newPatient);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> updatePatient(Patient patient) async {
    try {
      final updated = await DatabaseService.instance.db.updatePatient(patient);
      final idx = _patients.indexWhere((p) => p.id == patient.id);
      if (idx != -1) {
        _patients[idx] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> deletePatient(String patientId) async {
    try {
      await DatabaseService.instance.db.deletePatient(patientId);
      _patients.removeWhere((p) => p.id == patientId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // --- Appointment Operations ---
  Future<bool> createAppointment(Appointment appointment) async {
    try {
      final newApt = await DatabaseService.instance.db.createAppointment(appointment);
      _appointments.removeWhere((a) => a.id == newApt.id);
      _appointments.add(newApt);
      notifyListeners();
      refreshDataInBackground(appointment.hospitalId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> updateAppointmentStatus(String appointmentId, AppointmentStatus status, String hospitalId, {String? doctorId}) async {
    try {
      final updated = await DatabaseService.instance.db.updateAppointmentStatus(appointmentId, status, doctorId: doctorId);
      final idx = _appointments.indexWhere((a) => a.id == appointmentId);
      if (idx != -1) {
        _appointments[idx] = updated;
        notifyListeners();
      }
      refreshDataInBackground(hospitalId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> deleteAppointment(String appointmentId, String hospitalId) async {
    try {
      await DatabaseService.instance.db.deleteAppointment(appointmentId);
      _appointments.removeWhere((a) => a.id == appointmentId);
      notifyListeners();
      refreshDataInBackground(hospitalId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // --- Treatment Operations ---
  Future<bool> createTreatment(Treatment treatment, {String? doctorId}) async {
    try {
      final newTreatment = await DatabaseService.instance.db.createTreatment(treatment);
      _treatments.add(newTreatment);
      notifyListeners();
      refreshDataInBackground(treatment.hospitalId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> deleteTreatment(String treatmentId, String hospitalId) async {
    try {
      await DatabaseService.instance.db.deleteTreatment(treatmentId);
      _treatments.removeWhere((t) => t.id == treatmentId);
      _prescriptions.removeWhere((p) => p.treatmentId == treatmentId);
      notifyListeners();
      refreshDataInBackground(hospitalId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // --- Prescription Operations ---
  Future<bool> createPrescription(Prescription prescription, {String? doctorId}) async {
    try {
      final newPresc = await DatabaseService.instance.db.createPrescription(prescription);
      _prescriptions.add(newPresc);
      notifyListeners();
      refreshDataInBackground(prescription.hospitalId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // --- Billing Operations ---
  Future<bool> createBilling(Billing billing, {String? doctorId}) async {
    try {
      final newBilling = await DatabaseService.instance.db.createBilling(billing, doctorId: doctorId);
      _billings.add(newBilling);
      notifyListeners();
      refreshDataInBackground(billing.hospitalId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> updateBillingStatus(String billingId, String status, String? method, String hospitalId, {String? patientId, String? doctorId, bool isAdmin = false}) async {
    try {
      final updated = await DatabaseService.instance.db.updateBillingStatus(billingId, status, method, patientId: patientId, doctorId: doctorId, isAdmin: isAdmin);
      final idx = _billings.indexWhere((b) => b.id == billingId);
      if (idx != -1) {
        _billings[idx] = updated;
        notifyListeners();
      }
      refreshDataInBackground(hospitalId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> deleteBilling(String billingId, String hospitalId) async {
    try {
      await DatabaseService.instance.db.deleteBilling(billingId);
      _billings.removeWhere((b) => b.id == billingId);
      notifyListeners();
      refreshDataInBackground(hospitalId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // Helper method to sync data in background without blocking UI
  Future<void> refreshDataInBackground(String hospitalId) async {
    if (hospitalId.isEmpty) return;
    try {
      final results = await Future.wait([
        DatabaseService.instance.db.getAllDoctors(hospitalId),
        DatabaseService.instance.db.getAllNurses(hospitalId),
        DatabaseService.instance.db.getAllPatients(hospitalId),
        DatabaseService.instance.db.getAllAppointments(hospitalId),
        DatabaseService.instance.db.getAllTreatments(hospitalId),
        DatabaseService.instance.db.getAllPrescriptions(hospitalId),
        DatabaseService.instance.db.getAllBilling(hospitalId),
      ]);
      _doctors = results[0] as List<Doctor>;
      _nurses = results[1] as List<Nurse>;
      _patients = results[2] as List<Patient>;
      _appointments = results[3] as List<Appointment>;
      _treatments = results[4] as List<Treatment>;
      _prescriptions = results[5] as List<Prescription>;
      _billings = results[6] as List<Billing>;
      notifyListeners();
    } catch (_) {}
  }

  // --- Configuration Operations ---
  Future<bool> connectToSupabase(String url, String anonKey) async {
    _isLoading = true;
    notifyListeners();
    final success = await DatabaseService.instance.connectSupabase(url, anonKey);
    _isLoading = false;
    if (success) {
      notifyListeners();
    }
    return success;
  }

  Future<void> disconnectFromSupabase() async {
    _isLoading = true;
    notifyListeners();
    await DatabaseService.instance.disconnectSupabase();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> clearSupabaseCredentials() async {
    _isLoading = true;
    notifyListeners();
    await DatabaseService.instance.clearSupabaseCredentials();
    _isLoading = false;
    notifyListeners();
  }
}
