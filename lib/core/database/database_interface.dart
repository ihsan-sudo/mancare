import '../../models/models.dart';

abstract class DatabaseInterface {
  Future<void> initialize();

  // Hospital
  Future<Hospital?> getHospital();
  Future<Hospital?> getHospitalById(String hospitalId);
  Future<Hospital> registerHospital(Hospital hospital, String password);
  Future<Hospital?> loginHospital(String email, String password);
  Future<void> logoutHospital();

  // Doctors
  Future<List<Doctor>> getAllDoctors(String hospitalId);
  Future<Doctor?> getDoctorById(String doctorId);
  Future<Doctor?> loginDoctor(String email, String password);
  Future<Doctor?> getLoggedInDoctor();
  Future<Doctor> createDoctor(Doctor doctor, {String? password});
  Future<Doctor> updateDoctor(Doctor doctor);
  Future<void> deleteDoctor(String doctorId);

  // Nurses
  Future<List<Nurse>> getAllNurses(String hospitalId);
  Future<Nurse?> getNurseById(String nurseId);
  Future<Nurse> createNurse(Nurse nurse);
  Future<Nurse> updateNurse(Nurse nurse);
  Future<void> deleteNurse(String nurseId);

  // Patients
  Future<List<Patient>> getAllPatients(String hospitalId);
  Future<Patient?> getPatientById(String patientId);
  Future<Patient?> loginPatient(String email, String password);
  Future<Patient?> getLoggedInPatient();
  Future<Patient> createPatient(Patient patient, {String? password});
  Future<Patient> updatePatient(Patient patient);
  Future<void> deletePatient(String patientId);

  // Appointments
  Future<List<Appointment>> getAllAppointments(String hospitalId);
  Future<List<Appointment>> getAppointmentsForPatient(String patientId);
  Future<List<Appointment>> getAppointmentsForDoctor(String doctorId);
  Future<Appointment> createAppointment(Appointment appointment, {String? doctorId});
  Future<Appointment> updateAppointmentStatus(String appointmentId, AppointmentStatus status, {String? doctorId});
  Future<void> deleteAppointment(String appointmentId);

  // Treatments (Medical Records)
  Future<List<Treatment>> getAllTreatments(String hospitalId);
  Future<List<Treatment>> getTreatmentsForPatient(String patientId);
  Future<Treatment> createTreatment(Treatment treatment);
  Future<void> deleteTreatment(String treatmentId);

  // Prescriptions
  Future<List<Prescription>> getAllPrescriptions(String hospitalId);
  Future<List<Prescription>> getPrescriptionsForPatient(String patientId);
  Future<List<Prescription>> getPrescriptionsForTreatment(String treatmentId);
  Future<Prescription> createPrescription(Prescription prescription);

  // Billing
  Future<List<Billing>> getAllBilling(String hospitalId);
  Future<List<Billing>> getBillingForPatient(String patientId);
  Future<Billing> createBilling(Billing billing, {String? doctorId});
  Future<Billing> updateBillingStatus(String billingId, String status, String? method, {String? patientId, String? doctorId, bool isAdmin = false});
  Future<void> deleteBilling(String billingId);
}
