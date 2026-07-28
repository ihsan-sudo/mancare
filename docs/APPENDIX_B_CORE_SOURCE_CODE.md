# APPENDIX B: CORE SOURCE CODE

---

## B.1 main.dart — Application Entry Point & Role-Based Routing

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/database/database_service.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/database_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/hospital/hospital_dashboard.dart';
import 'screens/doctor/doctor_dashboard.dart';
import 'screens/patient/patient_dashboard.dart';
import 'models/models.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService.instance.initialize();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..checkSession()),
        ChangeNotifierProvider(create: (_) => DatabaseProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Healthcare Hospital Suite',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      home: const AuthGate(),
    );
  }
}

/// AuthGate — resolves loading → login → dashboard routing
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    if (auth.isLoading) return const SplashLoadingScreen();
    if (!auth.isLoggedIn) return const LoginScreen();
    return const DashboardGate();
  }
}

/// DashboardGate — routes to role-specific dashboard
class DashboardGate extends StatelessWidget {
  const DashboardGate({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    if (!auth.isLoggedIn) return const LoginScreen();
    switch (auth.userRole) {
      case UserRole.admin:   return const HospitalDashboard();
      case UserRole.doctor:  return const DoctorDashboard();
      case UserRole.patient: return const PatientDashboard();
    }
  }
}
```

---

## B.2 models/models.dart — Core Data Models (Excerpt)

```dart
// User Role Enum
enum UserRole { admin, doctor, patient }

// Appointment Status Enum
enum AppointmentStatus { pending, approved, completed, cancelled }

// ── Hospital ───────────────────────────────────────────────────────────────
class Hospital {
  final String id, name, address, phone, email;
  final String licenseNumber, type, adminName, adminEmail;
  final DateTime registrationDate;

  factory Hospital.fromJson(Map<String, dynamic> json) => Hospital(
    id: json['id'],
    name: json['name'],
    address: json['address'],
    phone: json['phone'],
    email: json['email'],
    licenseNumber: json['license_number'],
    type: json['type'],
    adminName: json['admin_name'],
    adminEmail: json['admin_email'],
    registrationDate: DateTime.parse(
      json['registration_date'] ?? DateTime.now().toIso8601String(),
    ),
  );
}

// ── Doctor ─────────────────────────────────────────────────────────────────
class Doctor {
  final String id, hospitalId, name, email, phone, gender;
  final String specialization, qualification, licenseNumber, department, bio;
  final int yearsOfExperience;
  final double consultationFee;
  final Map<String, dynamic> availabilityHours;
}

// ── Patient ────────────────────────────────────────────────────────────────
class Patient {
  final String id, hospitalId, name, email, phone, gender;
  final String bloodGroup, address, emergencyContact;
  final String allergies, medicalHistory, insuranceNumber;
  final DateTime dateOfBirth;
}

// ── Appointment ────────────────────────────────────────────────────────────
class Appointment {
  final String id, hospitalId, patientId, doctorId, timeSlot, notes;
  final DateTime appointmentDate;
  final AppointmentStatus status;
  // Joined display fields
  final String? patientName, doctorName, departmentName;
}

// ── Treatment ──────────────────────────────────────────────────────────────
class Treatment {
  final String id, hospitalId, patientId, doctorId;
  final String? appointmentId;
  final String diagnosis, treatmentPlan, notes;
  final DateTime createdAt;
  final String? patientName, doctorName;
}

// ── Prescription ───────────────────────────────────────────────────────────
class Prescription {
  final String id, hospitalId, patientId, doctorId;
  final String? treatmentId;
  final String medicationName, dosage, frequency, duration, instructions, notes;
  final DateTime createdAt;
  final List<dynamic> medications; // JSONB multi-drug array
}

// ── Billing ────────────────────────────────────────────────────────────────
class Billing {
  final String id, hospitalId, patientId, paymentStatus;
  final String? appointmentId, paymentMethod;
  final double totalAmount, discount, netAmount;
  final List<dynamic> billingItems; // JSONB line items array
  final DateTime createdAt;
  final String? patientName;
}
```

---

## B.3 core/database/database_service.dart — Dual-Mode Database Manager

```dart
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'database_interface.dart';
import 'local_database.dart';
import 'supabase_database.dart';

class DatabaseService {
  static const String targetUrl = 'https://qdlfhgrppwcgaffmvprp.supabase.co';
  static const String targetAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';

  static final DatabaseService instance = DatabaseService._internal();
  DatabaseService._internal();

  late DatabaseInterface _db;
  bool _isSupabaseConfigured = false;
  bool _useSupabase = false;

  DatabaseInterface get db => _db;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('supabase_url', targetUrl);
    await prefs.setString('supabase_anon_key', targetAnonKey);
    await prefs.setBool('use_supabase', true);
    _useSupabase = true;

    try {
      await Supabase.initialize(
        url: targetUrl,
        anonKey: targetAnonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      _isSupabaseConfigured = true;
    } catch (e) {
      if (e.toString().contains('already been initialized')) {
        _isSupabaseConfigured = true;
      } else {
        _isSupabaseConfigured = false;
        _useSupabase = false;
      }
    }

    _db = (_useSupabase && _isSupabaseConfigured)
        ? SupabaseDatabase()
        : LocalDatabase();

    await _db.initialize();
  }
}
```

---

## B.4 providers/auth_provider.dart — Authentication State Management

```dart
import 'package:flutter/material.dart';
import '../core/database/database_service.dart';
import '../models/models.dart';

class AuthProvider extends ChangeNotifier {
  Hospital? _hospital;
  Doctor? _currentDoctor;
  Patient? _currentPatient;
  UserRole _userRole = UserRole.admin;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoggedIn =>
      _hospital != null || _currentDoctor != null || _currentPatient != null;
  UserRole get userRole => _userRole;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get hospitalId =>
      _hospital?.id ?? _currentDoctor?.hospitalId ?? _currentPatient?.hospitalId ?? '';

  /// Cascading multi-role login resolution
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // 1. Try Hospital Admin
    try {
      _hospital = await DatabaseService.instance.db
          .loginHospital(email.trim(), password.trim());
      if (_hospital != null) {
        _userRole = UserRole.admin;
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      if (e.toString().contains('confirm') || e.toString().contains('not verified')) {
        _errorMessage = 'Email confirmation is pending. Please verify your email.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    }

    // 2. Try Doctor
    try {
      _currentDoctor = await DatabaseService.instance.db
          .loginDoctor(email.trim(), password.trim());
      if (_currentDoctor != null) {
        _userRole = UserRole.doctor;
        _hospital = await DatabaseService.instance.db
            .getHospitalById(_currentDoctor!.hospitalId);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (_) {}

    // 3. Try Patient
    try {
      _currentPatient = await DatabaseService.instance.db
          .loginPatient(email.trim(), password.trim());
      if (_currentPatient != null) {
        _userRole = UserRole.patient;
        _hospital = await DatabaseService.instance.db
            .getHospitalById(_currentPatient!.hospitalId);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (_) {}

    _errorMessage = 'Invalid email or password';
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    await DatabaseService.instance.db.logoutHospital();
    _hospital = null;
    _currentDoctor = null;
    _currentPatient = null;
    _errorMessage = null;
    notifyListeners();
  }
}
```

---

## B.5 supabase_schema_mancare.sql — Database Creation Reference

> See **Appendix A** for the complete database schema SQL script.

---

## B.6 Key Architectural Patterns Used

### B.6.1 Abstract Factory Pattern — Database Layer

```
DatabaseInterface (abstract)
├── SupabaseDatabase (concrete: cloud mode)
└── LocalDatabase (concrete: offline mode)

DatabaseService.initialize() → selects concrete implementation
```

### B.6.2 Observer Pattern — State Management

```
ChangeNotifier (AuthProvider, DatabaseProvider)
    └── notifyListeners() → rebuilds Consumer<T> widgets

Provider.of<AuthProvider>(context) → reads current state
context.watch<AuthProvider>() → subscribes to changes
context.read<AuthProvider>() → one-time reads (no subscription)
```

### B.6.3 Repository Pattern — Data Access

```
DatabaseProvider (repository)
├── List<Doctor> doctors — cached doctor list
├── Future<void> loadDoctors(hospitalId) — fetch & cache
├── Future<void> addDoctor(doctor, password) — create & update cache
└── Future<void> deleteDoctor(id) — remove from DB & cache
```

### B.6.4 Immutable Data Model Pattern

```dart
// Models use copyWith() for immutable updates
final updatedDoctor = doctor.copyWith(consultationFee: 5000.00);
// Original doctor object unchanged; new instance created
```

---

*End of Appendix B*

---

*End of Mancare Project Documentation*
