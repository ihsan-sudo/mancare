# CHAPTER 3: SYSTEM ANALYSIS AND DESIGN

---

## 3.1 SYSTEM REQUIREMENTS ANALYSIS

### 3.1.1 Functional Requirements

The following functional requirements were elicited through domain analysis, literature review, and stakeholder consultation:

**FR-01: Hospital Registration & Administrator Authentication**  
The system shall allow new hospitals to register by providing hospital name, address, phone number, email, license number, hospital type, administrator name, and administrator email with a secure password. The system shall authenticate hospital administrators using email and password credentials.

**FR-02: Multi-Role Authentication**  
The system shall authenticate three distinct user roles — Hospital Administrator, Doctor, and Patient — and route each to a role-specific dashboard upon successful login.

**FR-03: Doctor Management**  
The system shall enable hospital administrators to add, view, edit, and delete doctor profiles including specialization, qualification, license number, department, years of experience, consultation fee, biography, and availability hours.

**FR-04: Nurse Management**  
The system shall enable hospital administrators to add, view, edit, and delete nurse profiles including qualification, department, shift assignment (Morning, Afternoon, Night), and specialization.

**FR-05: Patient Management**  
The system shall enable hospital administrators and doctors to register patients with full demographic details including date of birth, gender, blood group, address, emergency contacts, allergies, medical history, and insurance information.

**FR-06: Appointment Scheduling**  
The system shall support appointment creation linking a specific patient to a specific doctor with date, time slot selection, and status tracking (pending, approved, completed, cancelled).

**FR-07: Treatment Record Management**  
The system shall allow doctors and administrators to create and manage treatment records linking appointments to diagnoses, treatment plans, and clinical notes.

**FR-08: Prescription Management**  
The system shall allow doctors to issue prescriptions linked to treatment records, specifying medication name, dosage, frequency, duration, and administration instructions.

**FR-09: Billing Management**  
The system shall generate billing records linked to patient appointments with itemized billing line items, discount application, net amount calculation, and payment status tracking (unpaid/paid).

**FR-10: Reporting & Analytics Dashboard**  
The system shall provide hospital administrators with a statistical reporting dashboard showing key performance metrics: total patients, total appointments by status, total revenue, top performing doctors, and department workload distribution.

**FR-11: Patient Self-Service**  
The system shall allow patients to view their appointment history, medical records, treatments, and prescriptions from a dedicated patient portal.

**FR-12: Appointment Booking by Patients**  
The system shall allow patients to browse available doctors and book appointments with date and time slot selection.

**FR-13: Doctor Clinical Dashboard**  
The system shall provide doctors with a dashboard showing daily appointments, assigned patient list, and quick access to clinical action functions (record treatment, issue prescription).

**FR-14: Dual Database Mode**  
The system shall support both Supabase cloud database and local SharedPreferences storage, with transparent switching via a database interface abstraction layer.

---

### 3.1.2 Non-Functional Requirements

| Requirement ID | Category | Requirement |
|----------------|----------|-------------|
| NFR-01 | Performance | Application UI must maintain 60fps rendering on mid-range Android and iOS devices |
| NFR-02 | Performance | Database query response time must not exceed 500ms for standard CRUD operations |
| NFR-03 | Availability | Supabase backend must achieve 99.5%+ uptime via cloud infrastructure |
| NFR-04 | Reliability | Offline local database fallback must activate automatically when cloud is unavailable |
| NFR-05 | Usability | All primary operations must be completable within 3 taps/interactions from the dashboard |
| NFR-06 | Security | Role-based access must be enforced at both application and database layers |
| NFR-07 | Security | Patient health data must not be accessible across hospital boundaries (data isolation) |
| NFR-08 | Scalability | Database schema must support growth to 10,000+ patients per hospital without restructuring |
| NFR-09 | Maintainability | Code must follow Clean Architecture principles with separated data, domain, and presentation layers |
| NFR-10 | Portability | Application must compile and run on Android API 26+, iOS 13+, and modern web browsers |

---

## 3.2 SOFTWARE DEVELOPMENT METHODOLOGY

Mancare was developed using the **Agile Software Development Methodology**, specifically adopting a modified **Scrum framework** adapted for a solo developer academic project context. The choice of Agile was justified by:

1. **Evolving Requirements:** Clinical workflow requirements were progressively refined through iterative development cycles as domain knowledge deepened.
2. **Incremental Delivery:** The modular architecture allowed each user role's portal (Administrator, Doctor, Patient) to be delivered and tested as a complete, working increment before proceeding to the next.
3. **Rapid Prototyping:** Flutter's hot reload capability enabled immediate visual feedback during UI development, supporting rapid iteration on interface designs.

**Development Sprints:**

| Sprint | Duration | Deliverables |
|--------|----------|-------------|
| Sprint 1 | 2 weeks | Project setup, database schema design, Supabase provisioning, core models |
| Sprint 2 | 2 weeks | Authentication system, login/registration screens, role routing |
| Sprint 3 | 3 weeks | Hospital Admin portal: Doctor, Nurse, Patient management screens |
| Sprint 4 | 2 weeks | Appointment, Treatment, Prescription management screens |
| Sprint 5 | 2 weeks | Billing module, Reporting dashboard |
| Sprint 6 | 2 weeks | Doctor Dashboard, Patient medical records screen |
| Sprint 7 | 2 weeks | Patient portal: dashboard, appointment booking |
| Sprint 8 | 1 week | System testing, bug fixing, documentation |

---

## 3.3 SYSTEM ARCHITECTURE OVERVIEW

Mancare implements a **three-tier, cloud-native, role-based mobile architecture** consisting of:

```
┌─────────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                           │
│   Flutter Mobile/Web App — Role-Based Dashboard Routing         │
│   [AdminDashboard] [DoctorDashboard] [PatientDashboard]         │
├─────────────────────────────────────────────────────────────────┤
│                    STATE MANAGEMENT LAYER                        │
│   Provider Pattern — AuthProvider | DatabaseProvider            │
│   [AuthGate] [DashboardGate] [ChangeNotifierProvider]           │
├──────────────────────────┬──────────────────────────────────────┤
│     CLOUD DATABASE       │      LOCAL DATABASE FALLBACK         │
│  SupabaseDatabase         │      LocalDatabase                  │
│  (Supabase PostgreSQL)    │      (SharedPreferences)            │
│  Online Mode              │      Offline Fallback Mode          │
└──────────────────────────┴──────────────────────────────────────┘
                           │
              ┌────────────▼────────────┐
              │   DatabaseInterface     │
              │   (Abstract Layer)      │
              └─────────────────────────┘
                           │
              ┌────────────▼────────────┐
              │   DatabaseService       │
              │   (Singleton Manager)   │
              └─────────────────────────┘
```

**Architecture Components:**

1. **Presentation Layer:** Flutter widget tree with role-differentiated screen sets for each user role. The `AuthGate` widget acts as the entry point router, delegating to `DashboardGate` which selects the appropriate role-specific dashboard.

2. **State Management Layer:** The `provider` package manages application state across two primary providers:
   - `AuthProvider`: Manages authentication state, current user identity, and user role resolution.
   - `DatabaseProvider`: Manages data loading state and CRUD operations for all clinical entities.

3. **Database Abstraction Layer:** A `DatabaseInterface` abstract class defines the contract for all database operations. Two concrete implementations exist: `SupabaseDatabase` (cloud) and `LocalDatabase` (offline fallback). The `DatabaseService` singleton selects the active implementation at startup.

---

## 3.4 USE CASE DIAGRAMS

### 3.4.1 Hospital Administrator Use Cases

```
Hospital Administrator
        │
        ├── Register Hospital
        ├── Login to System
        ├── Manage Doctors (Add / View / Edit / Delete)
        ├── Manage Nurses (Add / View / Edit / Delete)
        ├── Manage Patients (Add / View / Edit / Delete)
        ├── Manage Appointments (Add / View / Edit / Update Status)
        ├── Manage Treatments (Add / View / Edit)
        ├── Manage Prescriptions (Add / View)
        ├── Manage Billing (Add / View / Mark as Paid)
        ├── View Reports & Analytics Dashboard
        └── Logout
```

### 3.4.2 Doctor Use Cases

```
Doctor
    │
    ├── Login to System
    ├── View Personal Dashboard (Today's Appointments)
    ├── View Patient List
    ├── Record Treatment / Diagnosis
    ├── Issue Prescription
    ├── View Patient Medical Records
    ├── View Patient History
    └── Logout
```

### 3.4.3 Patient Use Cases

```
Patient
    │
    ├── Login to System
    ├── View Personal Dashboard
    ├── Browse Available Doctors
    ├── Book Appointment (Select Doctor, Date, Time Slot)
    ├── View Appointment History
    ├── View Medical Records & Treatments
    ├── View Prescriptions
    └── Logout
```

---

## 3.5 DATA FLOW DIAGRAMS (DFDs)

### 3.5.1 Level 0 — Context Diagram

```
[Hospital Administrator] ──► [MANCARE SYSTEM] ◄── [Doctor]
                                     │
                              [Patient] ◄──────────────┘
                                     │
                              [Supabase PostgreSQL
                               Cloud Database]
```

### 3.5.2 Level 1 — Administrator Subsystem

```
Admin Login ──► Verify Credentials ──► Load Hospital Profile
                                              │
                    ┌─────────────────────────┤
                    ▼                         ▼
            [Staff Management]       [Clinical Records]
            - Add Doctor             - Manage Appointments
            - Edit Doctor            - Manage Treatments
            - Delete Doctor          - Manage Prescriptions
            - Add Nurse              - Manage Billing
            - Edit Nurse             
                    │                         │
                    ▼                         ▼
            [Supabase: doctors,      [Supabase: appointments,
             nurses tables]           treatments, billing tables]
                    │
                    ▼
            [Reports Dashboard]
            - Statistical Analytics
            - Performance Metrics
```

### 3.5.3 Level 1 — Doctor Subsystem

```
Doctor Login ──► Verify Credentials ──► Load Doctor Profile
                                              │
                    ┌─────────────────────────┤
                    ▼                         ▼
         [Appointment Management]    [Clinical Actions]
         - View Daily Appointments   - Record Diagnosis
         - Approve Appointments      - Create Treatment Plan
         - Mark Completed            - Issue Prescription
                    │                         │
                    ▼                         ▼
         [Supabase: appointments]    [Supabase: treatments,
                                      prescriptions tables]
```

### 3.5.4 Level 1 — Patient Subsystem

```
Patient Login ──► Verify Credentials ──► Load Patient Profile
                                              │
                    ┌─────────────────────────┤
                    ▼                         ▼
          [Appointment Booking]      [Medical Records View]
          - Browse Doctors           - View Diagnoses
          - Select Time Slot         - View Treatments
          - Confirm Booking          - View Prescriptions
                    │                         │
                    ▼                         ▼
          [Supabase: appointments]   [Supabase: treatments,
                                      prescriptions tables]
```

---

## 3.6 ENTITY-RELATIONSHIP DIAGRAM (ERD)

```
┌──────────────┐         ┌─────────────────┐
│   HOSPITALS  │ 1     * │    DOCTORS       │
│──────────────│─────────│─────────────────│
│ id (PK)      │         │ id (PK)          │
│ name         │         │ hospital_id (FK) │
│ address      │         │ name             │
│ phone        │         │ specialization   │
│ email        │         │ department       │
│ license_no   │         │ consultation_fee │
│ type         │         │ availability_hrs │
│ admin_name   │         └────────┬────────┘
│ admin_email  │                  │
└──────┬───────┘                  │
       │                          │
       │ 1                *       │
       │         ┌────────────────┘
       │         ▼
       │  ┌──────────────────┐
       │  │    NURSES         │
       │  │──────────────────│
       │  │ id (PK)           │
       │  │ hospital_id (FK) │
       │  │ name             │
       │  │ department       │
       │  │ shift            │
       │  └──────────────────┘
       │
       │ 1               *
       ├─────────────────────────►┌──────────────────┐
       │                          │    PATIENTS       │
       │                          │──────────────────│
       │                          │ id (PK)           │
       │                          │ hospital_id (FK) │
       │                          │ name             │
       │                          │ date_of_birth    │
       │                          │ blood_group      │
       │                          │ allergies        │
       │                          │ medical_history  │
       │                          └────────┬─────────┘
       │                                   │
       │                    ┌──────────────┤
       │                    ▼              │
       │         ┌──────────────────┐      │
       │         │  APPOINTMENTS    │      │
       │         │──────────────────│      │
       │         │ id (PK)          │      │
       │         │ hospital_id (FK) │      │
       │         │ patient_id (FK)  │◄─────┘
       │         │ doctor_id (FK)   │◄─────────────┐
       │         │ appointment_date │              │
       │         │ time_slot        │              │
       │         │ status           │              │
       │         └────────┬─────────┘              │
       │                  │                        │
       │                  ▼                        │
       │         ┌──────────────────┐              │
       │         │   TREATMENTS     │              │
       │         │──────────────────│              │
       │         │ id (PK)          │              │
       │         │ appointment_id   │              │
       │         │ patient_id (FK)  │              │
       │         │ doctor_id (FK)   │──────────────┘
       │         │ diagnosis        │
       │         │ treatment_plan   │
       │         └────────┬─────────┘
       │                  │
       │                  ▼
       │         ┌──────────────────┐
       │         │  PRESCRIPTIONS   │
       │         │──────────────────│
       │         │ id (PK)          │
       │         │ treatment_id (FK)│
       │         │ patient_id (FK)  │
       │         │ medication_name  │
       │         │ dosage           │
       │         │ frequency        │
       │         └──────────────────┘
       │
       └───────────────►┌──────────────────┐
                        │    BILLING       │
                        │──────────────────│
                        │ id (PK)          │
                        │ hospital_id (FK) │
                        │ appointment_id   │
                        │ patient_id (FK)  │
                        │ total_amount     │
                        │ discount         │
                        │ net_amount       │
                        │ payment_status   │
                        │ billing_items    │
                        └──────────────────┘
```

---

## 3.7 DATABASE DESIGN

### 3.7.1 Database Tables Summary

| Table | Primary Key | Foreign Keys | Purpose |
|-------|------------|--------------|---------|
| `hospitals` | `id` (TEXT) | — | Hospital organization profiles |
| `doctors` | `id` (TEXT) | `hospital_id` | Doctor personnel records |
| `nurses` | `id` (TEXT) | `hospital_id` | Nursing staff records |
| `patients` | `id` (TEXT) | `hospital_id` | Patient demographic and medical profiles |
| `appointments` | `id` (TEXT) | `hospital_id`, `patient_id`, `doctor_id` | Appointment scheduling records |
| `treatments` | `id` (TEXT) | `hospital_id`, `appointment_id`, `patient_id`, `doctor_id` | Clinical treatment and diagnosis records |
| `prescriptions` | `id` (TEXT) | `hospital_id`, `treatment_id`, `patient_id`, `doctor_id` | Medication prescription records |
| `billing` | `id` (TEXT) | `hospital_id`, `appointment_id`, `patient_id` | Financial billing records |

### 3.7.2 Key Design Decisions

1. **TEXT Primary Keys:** All primary keys use prefixed TEXT strings (e.g., `hosp-{timestamp}`, `doc-{timestamp}`) rather than auto-incrementing integers, supporting client-side ID generation without database round-trips.
2. **Hospital Isolation:** Every patient-linked table includes a `hospital_id` foreign key, enabling Row Level Security policies to enforce strict data isolation between hospitals.
3. **JSONB Columns:** `availability_hours` (doctors), `billing_items` (billing), and `medications` (prescriptions legacy) use JSONB for flexible structured data without schema migrations.
4. **Cascade Deletes:** Child records are configured with `ON DELETE CASCADE` to maintain referential integrity when parent records are removed.
5. **Performance Indexes:** Dedicated indexes on all `hospital_id` foreign key columns ensure sub-millisecond filtering performance even with large datasets.

---

## 3.8 USER INTERFACE DESIGN

Mancare implements a **premium dark-mode design language** using the following design principles:

1. **Dark Theme Primary:** Default `ThemeMode.dark` with a deep midnight surface palette (`#0D1117`, `#161B22` backgrounds) providing clinical eye comfort for extended use.
2. **Gradient Accents:** Teal-to-blue gradient (`#00BFA5` → `#0288D1`) as the primary brand color accent, applied to action buttons, icons, and progress indicators.
3. **Google Fonts Typography:** `Poppins` font family for all headings and body text, providing modern healthcare-appropriate legibility.
4. **Card-Based Layout:** All data entities (doctors, nurses, patients, appointments) presented in elevated Material cards with subtle shadows and rounded corners.
5. **Tabbed Navigation:** Hospital Administrator dashboard uses a bottom navigation tab bar with sections: Overview, Doctors, Nurses, Patients, Appointments, Treatments, Billing, Reports.
6. **Dialog-Based CRUD:** Create and edit operations are presented in full-screen Modal Bottom Sheets or Dialogs rather than separate navigation routes, reducing navigation depth.
7. **Status Chips:** Appointment statuses (pending, approved, completed, cancelled) displayed as color-coded chips with semantic color associations (yellow/pending, green/approved, grey/completed, red/cancelled).

---

## 3.9 CHAPTER SUMMARY

This chapter presented the complete system analysis and design specification for Mancare. Functional and non-functional requirements were enumerated and categorized. The Agile development methodology was described with a sprint breakdown. The three-tier role-based cloud architecture was documented, followed by comprehensive use case diagrams, DFDs at context and component levels, a complete entity-relationship diagram, the relational database design specification, and the UI design principles. These design artifacts form the foundation for the implementation work described in Chapter 4.
