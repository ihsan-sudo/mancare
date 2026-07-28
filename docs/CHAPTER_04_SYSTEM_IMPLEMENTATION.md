# CHAPTER 4: SYSTEM IMPLEMENTATION

---

## 4.1 TECHNOLOGY STACK OVERVIEW

Mancare was implemented using a carefully selected open-source technology stack optimized for healthcare mobile application development:

| Component | Technology | Version | Role |
|-----------|-----------|---------|------|
| **Mobile Framework** | Flutter | SDK ^3.11.5 | Cross-platform UI framework (Android, iOS, Web) |
| **Programming Language** | Dart | ^3.11.5 | Primary development language |
| **Cloud Database** | Supabase PostgreSQL | Latest | Primary cloud data store |
| **Authentication** | Supabase Auth (PKCE flow) | 2.8.4 | Email/password authentication with JWT |
| **State Management** | Provider | ^6.1.2 | Application state management |
| **Local Storage** | SharedPreferences | ^2.2.3 | Offline local database fallback |
| **Typography** | Google Fonts (Poppins) | ^6.2.1 | Premium font rendering |
| **Internationalization** | intl | ^0.19.0 | Date/currency formatting |
| **UI Icons** | Material Icons + Cupertino Icons | ^1.0.8 | Icon system |

### 4.1.1 Flutter Package Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  provider: ^6.1.2        # State management
  google_fonts: ^6.2.1    # Poppins typography
  shared_preferences: ^2.2.3  # Local offline storage
  supabase_flutter: ^2.8.4    # Supabase cloud backend
  intl: ^0.19.0               # Date/number formatting
```

---

## 4.2 PROJECT STRUCTURE

The Mancare project follows a clean, feature-organized directory structure:

```
mancare/
├── lib/
│   ├── main.dart                    # App entry point, routing, AuthGate
│   ├── core/
│   │   ├── database/
│   │   │   ├── database_interface.dart   # Abstract DB contract
│   │   │   ├── database_service.dart     # Singleton DB manager
│   │   │   ├── supabase_database.dart    # Supabase implementation
│   │   │   └── local_database.dart       # SharedPreferences fallback
│   │   └── theme/
│   │       └── app_theme.dart            # Dark theme, gradients, tokens
│   ├── models/
│   │   └── models.dart                   # All data model classes
│   ├── providers/
│   │   ├── auth_provider.dart            # Authentication state
│   │   └── database_provider.dart        # Data CRUD state management
│   └── screens/
│       ├── auth/
│       │   ├── login_screen.dart         # Multi-role login screen
│       │   └── register_screen.dart      # Hospital registration screen
│       ├── hospital/                     # Admin portal screens
│       │   ├── hospital_dashboard.dart
│       │   ├── doctors_screen.dart
│       │   ├── nurses_screen.dart
│       │   ├── patients_screen.dart
│       │   ├── appointments_screen.dart
│       │   ├── treatments_screen.dart
│       │   ├── billing_screen.dart
│       │   └── (reports inside dashboard)
│       ├── doctor/                       # Doctor portal screens
│       │   ├── doctor_dashboard.dart
│       │   └── patient_medical_records_screen.dart
│       ├── patient/                      # Patient portal screens
│       │   ├── patient_dashboard.dart
│       │   └── book_appointment_screen.dart
│       ├── admin/                        # Supplementary admin views
│       │   ├── admin_dashboard.dart
│       │   ├── doctors_list_screen.dart
│       │   ├── patients_list_screen.dart
│       │   └── reports_screen.dart
│       ├── settings/
│       └── shared/
├── supabase_schema_mancare.sql           # Database creation script
└── pubspec.yaml
```

---

## 4.3 DATABASE LAYER IMPLEMENTATION

### 4.3.1 Database Interface Abstraction

Mancare employs a `DatabaseInterface` abstract class defining the contract for all data operations:

```dart
abstract class DatabaseInterface {
  Future<void> initialize();

  // Hospital Operations
  Future<Hospital?> registerHospital(Hospital hospital, String password);
  Future<Hospital?> loginHospital(String email, String password);
  Future<Hospital?> getHospital();
  Future<Hospital?> getHospitalById(String hospitalId);
  Future<void> logoutHospital();

  // Doctor Operations
  Future<List<Doctor>> getDoctors(String hospitalId);
  Future<Doctor> addDoctor(Doctor doctor, String password);
  Future<void> updateDoctor(Doctor doctor);
  Future<void> deleteDoctor(String id);
  Future<Doctor?> loginDoctor(String email, String password);

  // Nurse Operations
  Future<List<Nurse>> getNurses(String hospitalId);
  Future<Nurse> addNurse(Nurse nurse);
  Future<void> updateNurse(Nurse nurse);
  Future<void> deleteNurse(String id);

  // Patient Operations
  Future<List<Patient>> getPatients(String hospitalId);
  Future<Patient> addPatient(Patient patient, String password);
  Future<void> updatePatient(Patient patient);
  Future<void> deletePatient(String id);
  Future<Patient?> loginPatient(String email, String password);

  // Appointment, Treatment, Prescription, Billing Operations
  // ... (full interface defined in database_interface.dart)
}
```

### 4.3.2 DatabaseService Singleton

The `DatabaseService` singleton manages initialization and mode selection:

```dart
class DatabaseService {
  static const String targetUrl = 'https://qdlfhgrppwcgaffmvprp.supabase.co';
  static const String targetAnonKey = '...';

  static final DatabaseService instance = DatabaseService._internal();
  late DatabaseInterface _db;

  Future<void> initialize() async {
    // Attempt Supabase initialization
    await Supabase.initialize(
      url: targetUrl,
      anonKey: targetAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
    _db = SupabaseDatabase();  // or LocalDatabase() on failure
    await _db.initialize();
  }
}
```

### 4.3.3 Supabase Cloud Database Implementation

The `SupabaseDatabase` class implements all `DatabaseInterface` methods using Supabase's PostgREST client:

```dart
class SupabaseDatabase implements DatabaseInterface {
  SupabaseClient get _client => Supabase.instance.client;

  @override
  Future<List<Doctor>> getDoctors(String hospitalId) async {
    final response = await _client
        .from('doctors')
        .select()
        .eq('hospital_id', hospitalId)
        .order('name');
    return (response as List).map((e) => Doctor.fromJson(e)).toList();
  }

  @override
  Future<Doctor> addDoctor(Doctor doctor, String password) async {
    // Create Supabase Auth user for the doctor
    final authResp = await _client.auth.signUp(
      email: doctor.email,
      password: password,
    );
    // Insert doctor profile record
    await _client.from('doctors').insert(doctor.toJson());
    return doctor;
  }

  // ... all other implementations
}
```

---

## 4.4 AUTHENTICATION & ROLE MANAGEMENT

### 4.4.1 AuthProvider State Management

The `AuthProvider` class manages the complete authentication lifecycle:

```dart
class AuthProvider extends ChangeNotifier {
  Hospital? _hospital;
  Doctor? _currentDoctor;
  Patient? _currentPatient;
  UserRole _userRole = UserRole.admin;
  bool _isLoading = false;

  bool get isLoggedIn => 
    _hospital != null || _currentDoctor != null || _currentPatient != null;

  Future<bool> login(String email, String password) async {
    // 1. Try Hospital Admin login
    _hospital = await DatabaseService.instance.db
        .loginHospital(email, password);
    if (_hospital != null) { _userRole = UserRole.admin; return true; }

    // 2. Try Doctor login
    _currentDoctor = await DatabaseService.instance.db
        .loginDoctor(email, password);
    if (_currentDoctor != null) { _userRole = UserRole.doctor; return true; }

    // 3. Try Patient login
    _currentPatient = await DatabaseService.instance.db
        .loginPatient(email, password);
    if (_currentPatient != null) { _userRole = UserRole.patient; return true; }

    return false;
  }
}
```

### 4.4.2 Role-Based Navigation Routing

The `main.dart` `DashboardGate` widget routes users to role-specific dashboards:

```dart
class DashboardGate extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    switch (auth.userRole) {
      case UserRole.admin:
        return const HospitalDashboard();
      case UserRole.doctor:
        return const DoctorDashboard();
      case UserRole.patient:
        return const PatientDashboard();
    }
  }
}
```

---

## 4.5 HOSPITAL ADMINISTRATOR MODULE IMPLEMENTATION

### 4.5.1 Hospital Dashboard

The Hospital Administrator dashboard (`hospital_dashboard.dart`) implements a tabbed navigation interface with eight operational sections:

- **Overview Tab:** Key performance indicators (KPIs) — total doctors, nurses, patients, today's appointments, monthly revenue, pending billings. Animated stat cards with gradient icons.
- **Doctors Tab:** Full doctor roster management with CRUD operations via modal bottom sheets.
- **Nurses Tab:** Nursing staff management with shift assignment and department categorization.
- **Patients Tab:** Patient registration and demographic management with medical history fields.
- **Appointments Tab:** Appointment scheduling matrix with status-based filtering and calendar selection.
- **Treatments Tab:** Clinical treatment record management linking diagnoses to specific appointments and doctors.
- **Billing Tab:** Financial billing management with itemized invoice generation and payment status tracking.
- **Reports Tab:** Statistical analytics dashboard (described in Section 4.9).

### 4.5.2 Doctor Management Implementation

The `doctors_screen.dart` provides full CRUD for doctor profiles:

```dart
// Doctor addition via modal form
Future<void> _showAddDoctorDialog(BuildContext context) async {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => DoctorFormSheet(
      onSubmit: (doctor, password) async {
        await Provider.of<DatabaseProvider>(context, listen: false)
            .addDoctor(doctor, password);
      },
    ),
  );
}
```

**Doctor Profile Fields:**
- Name, Email, Phone, Gender
- Specialization, Qualification, License Number
- Department, Years of Experience
- Consultation Fee, Biography
- Availability Hours (JSONB: day-by-day time ranges)

### 4.5.3 Patient Management Implementation

Patient records include comprehensive medical profile data:

```dart
class Patient {
  final String id;
  final String hospitalId;
  final String name;
  final String email;
  final String phone;
  final DateTime dateOfBirth;
  final String gender;
  final String bloodGroup;    // A+, A-, B+, B-, AB+, AB-, O+, O-
  final String address;
  final String emergencyContact;
  final String allergies;     // Comma-separated known allergens
  final String medicalHistory; // Free-text chronic condition history
  final String insuranceNumber;
}
```

### 4.5.4 Appointment Management

Appointments are managed with a four-state lifecycle:

```
PENDING ──► APPROVED ──► COMPLETED
           └──► CANCELLED
```

Each appointment stores: `hospital_id`, `patient_id`, `doctor_id`, `appointment_date`, `time_slot`, `status`, and `notes`. The appointments screen displays a filtered, searchable list with status chip indicators and inline status update controls for administrators.

---

## 4.6 DOCTOR MODULE IMPLEMENTATION

### 4.6.1 Doctor Dashboard

The `DoctorDashboard` widget provides doctors with:

1. **Personal Profile Card:** Displays the doctor's name, specialization, department, and consultation fee.
2. **Today's Appointments Panel:** Lists all appointments scheduled for the current date, filterable by status (pending/approved/completed/cancelled), with quick action buttons to approve or mark completed.
3. **Patient List Panel:** Full list of patients registered at the doctor's hospital, with search and filter by name or medical condition.
4. **Quick Actions:** Floating action buttons for recording a new treatment or issuing a prescription directly from the dashboard.
5. **Statistics Row:** Shows total patients seen, appointments this month, and pending appointments count.

### 4.6.2 Treatment Recording

Doctors record clinical treatments through a dedicated form:

```dart
// Treatment form fields
class TreatmentForm {
  String patientId;       // Selected from dropdown
  String appointmentId;   // Optional: linked appointment
  String diagnosis;       // Required: primary diagnosis text
  String treatmentPlan;   // Required: clinical management plan
  String notes;           // Optional: additional clinical notes
}
```

### 4.6.3 Prescription Issuance

Prescriptions link to treatment records with full medication details:

```dart
class Prescription {
  String patientId;
  String doctorId;
  String treatmentId;      // Links to treatment record
  String medicationName;   // Drug name
  String dosage;           // e.g., "500mg"
  String frequency;        // e.g., "3 times daily"
  String duration;         // e.g., "7 days"
  String instructions;     // e.g., "Take after meals"
  List<Map> medications;   // JSONB array for multi-drug prescriptions
}
```

### 4.6.4 Patient Medical Records Screen

The `PatientMedicalRecordsScreen` provides doctors with a comprehensive patient history view showing:
- Patient demographic summary (age, blood group, allergies, medical history)
- Complete appointment history with status indicators
- All treatment records with diagnoses and treatment plans
- All prescriptions with medication details
- Treatment timeline visualization

---

## 4.7 PATIENT MODULE IMPLEMENTATION

### 4.7.1 Patient Dashboard

The `PatientDashboard` widget provides patients with:

1. **Personal Health Summary Card:** Blood group, allergies, age, and emergency contact displayed prominently.
2. **Upcoming Appointments Widget:** Next scheduled appointment with doctor name, specialization, and date/time.
3. **Recent Prescriptions Panel:** Latest prescriptions with medication names and dosage instructions.
4. **Quick Actions:** Book Appointment and View Records buttons.
5. **Health Stats Chips:** Total appointments, completed visits, and active prescriptions count.

### 4.7.2 Appointment Booking

The `BookAppointmentScreen` guides patients through a three-step booking flow:

**Step 1 — Doctor Selection:**
```dart
// Display available doctors with profile cards
ListView.builder(
  itemBuilder: (context, index) {
    final doctor = doctors[index];
    return DoctorSelectionCard(
      name: doctor.name,
      specialization: doctor.specialization,
      consultationFee: doctor.consultationFee,
      onTap: () => setState(() => _selectedDoctor = doctor),
    );
  },
)
```

**Step 2 — Date & Time Selection:**
- Calendar date picker for appointment date selection
- Pre-defined time slot grid: Morning (9:00 AM – 12:00 PM), Afternoon (1:00 PM – 4:00 PM), Evening (4:00 PM – 7:00 PM)

**Step 3 — Confirmation:**
- Review booking summary with doctor name, specialization, date, time slot, and consultation fee
- Submit appointment (creates record with `status: 'pending'` awaiting admin approval)

---

## 4.8 BILLING & FINANCIAL MODULE IMPLEMENTATION

The Billing module (`billing_screen.dart`) implements comprehensive financial management:

### 4.8.1 Billing Record Structure

```dart
class Billing {
  String id;
  String hospitalId;
  String? appointmentId;  // Optional appointment link
  String patientId;
  double totalAmount;
  double discount;
  double netAmount;       // = totalAmount - discount
  String paymentStatus;   // 'unpaid' | 'paid'
  String? paymentMethod;  // 'Cash' | 'Card' | 'Bank Transfer' | 'Insurance'
  List<Map> billingItems; // JSONB: [{ service, qty, unitPrice, amount }]
  DateTime createdAt;
}
```

### 4.8.2 Billing Operations

- **Create Bill:** Administrators create itemized bills linking to patients and appointments, adding multiple line items (consultation, procedures, medications, lab tests).
- **Discount Application:** Percentage or fixed-amount discount field automatically calculates net amount.
- **Payment Recording:** Mark bill as Paid with payment method selection and timestamp.
- **Bill Summary View:** Expandable bill cards showing full item breakdown, subtotals, discount, and net amount.
- **Billing Statistics:** Dashboard widget showing total revenue, total outstanding amount, and collection rate.

---

## 4.9 REPORTING MODULE IMPLEMENTATION

The reporting dashboard (`reports_screen.dart`) provides hospital administrators with operational analytics:

### 4.9.1 Key Performance Indicators (KPIs)

| Metric | Calculation | Display |
|--------|------------|---------|
| Total Patients | `COUNT(patients WHERE hospital_id = ?)` | Stat card |
| Total Appointments | `COUNT(appointments WHERE hospital_id = ?)` | Stat card |
| Completed Appointments | `COUNT(... WHERE status = 'completed')` | Stat card + percentage |
| Monthly Revenue | `SUM(billing.net_amount WHERE payment_status = 'paid' AND month = current)` | Revenue card |
| Outstanding Payments | `SUM(billing.net_amount WHERE payment_status = 'unpaid')` | Warning card |
| Total Staff | `COUNT(doctors) + COUNT(nurses)` | Stat card |

### 4.9.2 Department Analytics

The reports screen aggregates doctor counts and appointment volumes by department, providing:
- Department-wise patient load distribution
- Specialization frequency analysis
- Doctor performance ranking (appointments completed vs. pending)

### 4.9.3 Appointment Status Breakdown

A visual status distribution panel shows:
- Pending appointments (awaiting admin approval)
- Approved appointments (confirmed, upcoming)
- Completed appointments (fulfilled)
- Cancelled appointments (abandoned)

---

## 4.10 DATA MODEL IMPLEMENTATION

All eight core data entities are implemented as immutable Dart classes with:
- **Constructor:** All required fields enforced via named parameters
- **`fromJson()` factory:** JSON deserialization from Supabase API responses
- **`toJson()` method:** JSON serialization for API write operations
- **`copyWith()` method:** Immutable update pattern for state management

### 4.10.1 Core Data Models Summary

| Model Class | Key Fields |
|-------------|-----------|
| `Hospital` | id, name, address, phone, email, licenseNumber, type, adminName, adminEmail |
| `Doctor` | id, hospitalId, name, specialization, qualification, department, consultationFee, availabilityHours |
| `Nurse` | id, hospitalId, name, department, shift (Morning/Afternoon/Night), specialization |
| `Patient` | id, hospitalId, name, dateOfBirth, bloodGroup, allergies, medicalHistory, insuranceNumber |
| `Appointment` | id, hospitalId, patientId, doctorId, appointmentDate, timeSlot, status (enum) |
| `Treatment` | id, hospitalId, appointmentId, patientId, doctorId, diagnosis, treatmentPlan, notes |
| `Prescription` | id, hospitalId, treatmentId, patientId, doctorId, medicationName, dosage, frequency, duration |
| `Billing` | id, hospitalId, appointmentId, patientId, totalAmount, discount, netAmount, paymentStatus |

---

## 4.11 CHAPTER SUMMARY

This chapter presented a comprehensive walkthrough of the Mancare system implementation, covering the complete technology stack, the dual-database architecture, the role-based authentication system, and the implementation details of all major application modules — Administrator portal, Doctor clinical dashboard, Patient self-service portal, Billing module, and Reporting analytics. The code excerpts and architectural explanations demonstrate how Flutter's widget-based UI model, the Provider state management pattern, and Supabase's PostgREST API are combined to deliver a cohesive, production-quality hospital management application.
