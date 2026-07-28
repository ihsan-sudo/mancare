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

  Hospital? get hospital => _hospital;
  Doctor? get currentDoctor => _currentDoctor;
  Patient? get currentPatient => _currentPatient;
  UserRole get userRole => _userRole;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _hospital != null || _currentDoctor != null || _currentPatient != null;
  String? get errorMessage => _errorMessage;
  String get hospitalId => _hospital?.id ?? _currentDoctor?.hospitalId ?? _currentPatient?.hospitalId ?? '';

  AppUser? get currentUser {
    if (_userRole == UserRole.admin && _hospital != null) {
      return AppUser(id: _hospital!.id, name: _hospital!.adminName, email: _hospital!.adminEmail, role: UserRole.admin);
    } else if (_userRole == UserRole.doctor && _currentDoctor != null) {
      return AppUser(id: _currentDoctor!.id, name: _currentDoctor!.name, email: _currentDoctor!.email, role: UserRole.doctor);
    } else if (_userRole == UserRole.patient && _currentPatient != null) {
      return AppUser(id: _currentPatient!.id, name: _currentPatient!.name, email: _currentPatient!.email, role: UserRole.patient);
    }
    return null;
  }

  Future<void> checkSession() async {
    _isLoading = true;
    notifyListeners();

    try {
      _hospital = await DatabaseService.instance.db.getHospital();
      if (_hospital != null) {
        _userRole = UserRole.admin;
        _currentDoctor = null;
        _currentPatient = null;
      } else {
        _currentDoctor = await DatabaseService.instance.db.getLoggedInDoctor();
        if (_currentDoctor != null) {
          _userRole = UserRole.doctor;
          _hospital = await DatabaseService.instance.db.getHospitalById(_currentDoctor!.hospitalId);
          _currentPatient = null;
        } else {
          _currentPatient = await DatabaseService.instance.db.getLoggedInPatient();
          if (_currentPatient != null) {
            _userRole = UserRole.patient;
            _hospital = await DatabaseService.instance.db.getHospitalById(_currentPatient!.hospitalId);
            _currentDoctor = null;
          }
        }
      }
    } catch (_) {
      _hospital = null;
      _currentDoctor = null;
      _currentPatient = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> registerHospital({
    required String name,
    required String address,
    required String phone,
    required String email,
    required String licenseNumber,
    required String type,
    required String adminName,
    required String adminEmail,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final hospital = Hospital(
        id: 'hosp-${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        address: address,
        phone: phone,
        email: email,
        licenseNumber: licenseNumber,
        type: type,
        adminName: adminName,
        adminEmail: adminEmail,
        registrationDate: DateTime.now(),
      );

      _hospital = await DatabaseService.instance.db.registerHospital(hospital, password);
      _userRole = UserRole.admin;
      _currentDoctor = null;
      _currentPatient = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Registration failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final cleanEmail = email.trim();
    final cleanPassword = password.trim();
    String? lastError;

    // 1. First check if it's an Admin (Hospital)
    try {
      _hospital = await DatabaseService.instance.db.loginHospital(cleanEmail, cleanPassword);
      if (_hospital != null) {
        _userRole = UserRole.admin;
        _currentDoctor = null;
        _currentPatient = null;
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('[Mancare] Admin login attempt error: $e');
      lastError = e.toString();
      if (lastError.contains('confirm') || lastError.contains('not verified')) {
        _errorMessage = 'Email confirmation is pending. Please verify your email.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    }

    // 2. Check if it's a Doctor
    try {
      _currentDoctor = await DatabaseService.instance.db.loginDoctor(cleanEmail, cleanPassword);
      if (_currentDoctor != null) {
        _userRole = UserRole.doctor;
        _hospital = await DatabaseService.instance.db.getHospitalById(_currentDoctor!.hospitalId);
        _currentPatient = null;
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('[Mancare] Doctor login attempt error: $e');
      lastError = e.toString();
      if (lastError.contains('confirm') || lastError.contains('not verified')) {
        _errorMessage = 'Email confirmation is pending. Please verify your email.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    }

    // 3. Check if it's a Patient
    try {
      _currentPatient = await DatabaseService.instance.db.loginPatient(cleanEmail, cleanPassword);
      if (_currentPatient != null) {
        _userRole = UserRole.patient;
        _hospital = await DatabaseService.instance.db.getHospitalById(_currentPatient!.hospitalId);
        _currentDoctor = null;
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('[Mancare] Patient login attempt error: $e');
      lastError = e.toString();
      if (lastError.contains('confirm') || lastError.contains('not verified')) {
        _errorMessage = 'Email confirmation is pending. Please verify your email.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    }

    if (lastError != null && !lastError.contains('Invalid login credentials') && !lastError.contains('invalid_credentials')) {
      _errorMessage = lastError.replaceAll('AuthException: ', '');
    } else {
      _errorMessage = 'Invalid email or password';
    }
    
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

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
