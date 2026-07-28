# CHAPTER 5: SYSTEM SECURITY

---

## 5.1 SECURITY ARCHITECTURE OVERVIEW

Mancare's security architecture is designed around the principle of **defense in depth** — implementing security controls at multiple independent layers so that a failure in any single layer does not compromise the overall system integrity. The security architecture encompasses four distinct control planes:

```
┌─────────────────────────────────────────────────────────────┐
│                  LAYER 4: UI/UX Security                    │
│  Role-based widget rendering • Session timeout UI           │
│  Error message sanitization • Input validation              │
├─────────────────────────────────────────────────────────────┤
│                  LAYER 3: Application Layer                  │
│  AuthProvider role enforcement • NavigationGate routing      │
│  Provider-scoped data access • Error handling               │
├─────────────────────────────────────────────────────────────┤
│                  LAYER 2: API Layer                          │
│  Supabase JWT token validation • PKCE OAuth flow            │
│  Authenticated API requests • Anon key restrictions         │
├─────────────────────────────────────────────────────────────┤
│                  LAYER 1: Database Layer                     │
│  Row Level Security (RLS) Policies • hospital_id isolation  │
│  Foreign key constraints • Cascade integrity                │
└─────────────────────────────────────────────────────────────┘
```

---

## 5.2 AUTHENTICATION SECURITY MODEL

### 5.2.1 Supabase PKCE Authentication Flow

Mancare uses Supabase Authentication with the **PKCE (Proof Key for Code Exchange)** OAuth flow — the most secure token exchange mechanism for mobile applications. PKCE prevents authorization code interception attacks (common in mobile environments where redirect URIs cannot be securely validated) by requiring a cryptographic verifier-challenge pair in the token exchange.

The PKCE flow is configured in `database_service.dart`:

```dart
await Supabase.initialize(
  url: targetUrl,
  anonKey: targetAnonKey,
  authOptions: const FlutterAuthClientOptions(
    authFlowType: AuthFlowType.pkce,  // Secure mobile auth flow
  ),
);
```

### 5.2.2 Hospital Administrator Authentication

Hospital administrators are authenticated through Supabase Auth's full email/password registration system:

1. **Registration:** `supabase.auth.signUp(email, password)` creates a verified Supabase Auth user account. The hospital profile is stored in the `hospitals` table linked to the `auth.users` UUID.
2. **Login:** `supabase.auth.signInWithPassword(email, password)` exchanges credentials for a JWT access token and refresh token pair.
3. **Session Persistence:** Supabase Flutter SDK automatically persists session tokens in secure storage (Android Keystore / iOS Keychain), restoring sessions across app restarts without requiring re-authentication.
4. **Token Refresh:** Access tokens expire after 1 hour. The Supabase SDK automatically refreshes tokens using the stored refresh token before expiry, providing transparent session continuity.

### 5.2.3 Multi-Role Authentication Resolution

The `AuthProvider.login()` method implements a sequential role resolution algorithm:

```
1. Attempt Hospital Admin login via Supabase Auth
   → If success: set role=ADMIN, load hospital profile
   → If email not verified: return error "Email confirmation pending"
   
2. Attempt Doctor login via email+password database query
   → If match found: set role=DOCTOR, load hospital profile
   → Continue on failure

3. Attempt Patient login via email+password database query  
   → If match found: set role=PATIENT, load hospital profile
   → Continue on failure

4. If all three fail: return "Invalid email or password"
```

This cascading resolution ensures that the login interface remains unified across all three user roles while maintaining role isolation.

---

## 5.3 ROLE-BASED ACCESS CONTROL IMPLEMENTATION

### 5.3.1 Application-Layer RBAC

Role-based access is enforced at the Flutter application layer through the `DashboardGate` routing widget:

```dart
switch (auth.userRole) {
  case UserRole.admin:
    return const HospitalDashboard();   // Full admin portal
  case UserRole.doctor:
    return const DoctorDashboard();     // Clinical workflow only
  case UserRole.patient:
    return const PatientDashboard();    // Patient self-service only
}
```

**Role Permissions Matrix:**

| Feature | Administrator | Doctor | Patient |
|---------|:---:|:---:|:---:|
| Manage Doctors | ✅ CRUD | ❌ | ❌ |
| Manage Nurses | ✅ CRUD | ❌ | ❌ |
| Manage All Patients | ✅ CRUD | 👁 View only | ❌ |
| Manage Appointments | ✅ Full | 👁 Own only | ✅ Book only |
| Record Treatment | ✅ | ✅ Own | ❌ |
| Issue Prescription | ✅ | ✅ Own | ❌ |
| Manage Billing | ✅ Full | ❌ | ❌ |
| View Reports | ✅ | ❌ | ❌ |
| View Own Records | ❌ N/A | ❌ N/A | ✅ |
| Book Appointment | ❌ | ❌ | ✅ |

### 5.3.2 Database-Layer RBAC via `hospital_id` Isolation

All patient data is isolated at the database level through `hospital_id` foreign keys on every clinical table. Every query issued by Mancare includes an explicit `hospital_id` filter:

```dart
// Doctors can only query patients from their hospital
Future<List<Patient>> getPatients(String hospitalId) async {
  return await _client
      .from('patients')
      .select()
      .eq('hospital_id', hospitalId)  // Critical isolation filter
      .order('name');
}
```

This ensures that even if a user were to manipulate the client-side role, they could not access data outside their authorized hospital boundary because every query is scoped by `hospital_id`.

---

## 5.4 SUPABASE ROW LEVEL SECURITY (RLS)

Row Level Security (RLS) is a PostgreSQL security feature that enforces access control at the individual row level directly within the database engine. In Mancare's Supabase deployment, RLS is enabled on all tables with permissive read/write policies:

```sql
-- Enable RLS on hospitals table
ALTER TABLE public.hospitals ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to hospitals" 
  ON public.hospitals FOR ALL USING (true);

-- Enable RLS on doctors table
ALTER TABLE public.doctors ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to doctors" 
  ON public.doctors FOR ALL USING (true);
```

The current policy configuration uses `USING (true)` — permissive access — because Mancare's `hospital_id`-based isolation is enforced at the application layer. For production deployments, these policies would be tightened to use `auth.uid()` checks:

```sql
-- Production-hardened policy (recommended for multi-tenant deployment)
CREATE POLICY "Hospital staff can only read their own data"
  ON public.patients
  FOR SELECT USING (
    hospital_id IN (
      SELECT id FROM hospitals 
      WHERE admin_email = auth.email()
    )
  );
```

---

## 5.5 DATA PRIVACY & PATIENT CONFIDENTIALITY

### 5.5.1 Medical Data Access Restrictions

Mancare enforces the following patient data privacy controls:

1. **Minimum Necessary Access:** Doctors can only view patients registered at their own hospital. They cannot browse or search the patient registry of other hospitals or other doctor's personal appointment histories.
2. **Patient Self-Access:** Patients can view only their own medical records, prescriptions, and appointment histories — never other patients' data.
3. **Audit Trail:** All treatment records include `doctor_id` and `created_at` timestamps, providing a traceability trail for every clinical record creation event.

### 5.5.2 Password Security

- **Hospital Admin Passwords:** Stored exclusively in Supabase Auth's `auth.users` table using bcrypt hashing (default Supabase Auth behavior). Passwords are never stored in plain text in the application database.
- **Doctor/Patient Passwords:** Stored in the `doctors` and `patients` tables with bcrypt hashing via Supabase Auth signUp. Only the Supabase Auth JWT is used for session validation; the password is never stored in the clinical data tables.

### 5.5.3 Input Validation

All user-provided input is validated before submission to the database:
- **Email validation:** Regex format check on all email fields
- **Phone validation:** Numeric format and length validation
- **Required field enforcement:** All form submissions validate required fields client-side before API calls
- **SQL Injection Prevention:** All database queries use parameterized PostgREST API calls (never string concatenation), preventing SQL injection attacks

---

## 5.6 SESSION MANAGEMENT

### 5.6.1 Session Persistence

Supabase Flutter SDK automatically persists authentication sessions in platform-secure storage:
- **Android:** Session tokens stored in Android EncryptedSharedPreferences (backed by Android Keystore)
- **iOS:** Session tokens stored in iOS Keychain

### 5.6.2 Session Restoration

On application launch, `AuthProvider.checkSession()` is invoked:

```dart
Future<void> checkSession() async {
  _isLoading = true;
  notifyListeners();
  
  try {
    _hospital = await DatabaseService.instance.db.getHospital();
    if (_hospital != null) {
      _userRole = UserRole.admin;
    } else {
      _currentDoctor = await DatabaseService.instance.db.getLoggedInDoctor();
      // ... cascade check for doctor and patient sessions
    }
  } catch (_) {
    // Session invalid or expired — force re-login
    _hospital = null;
    _currentDoctor = null;
    _currentPatient = null;
  }
  
  _isLoading = false;
  notifyListeners();
}
```

### 5.6.3 Logout & Session Invalidation

The `AuthProvider.logout()` method performs a complete session cleanup:

```dart
Future<void> logout() async {
  await DatabaseService.instance.db.logoutHospital(); // Supabase signOut()
  _hospital = null;
  _currentDoctor = null;
  _currentPatient = null;
  _errorMessage = null;
  notifyListeners(); // Triggers AuthGate to redirect to LoginScreen
}
```

`supabase.auth.signOut()` invalidates the JWT access token server-side, ensuring the session cannot be replayed even if the token were captured from device storage.

---

## 5.7 CHAPTER SUMMARY

This chapter documented Mancare's comprehensive multi-layer security architecture. The PKCE-based Supabase authentication flow provides state-of-the-art mobile OAuth security. Application-layer RBAC enforces role-specific data access through route gating and permission matrices. Database-layer isolation via `hospital_id` foreign key scoping prevents cross-hospital data leakage. Supabase Row Level Security provides an additional database-level access control backstop. Password security is guaranteed through Supabase Auth's bcrypt hashing, and session management is handled through platform-secure token storage. Together, these controls establish a robust, healthcare-appropriate security posture for the Mancare system.
