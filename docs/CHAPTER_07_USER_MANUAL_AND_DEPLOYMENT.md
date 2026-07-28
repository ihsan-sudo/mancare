# CHAPTER 7: USER MANUAL AND DEPLOYMENT GUIDE

---

## 7.1 SYSTEM REQUIREMENTS

### 7.1.1 End-User Device Requirements

| Component | Minimum Requirement | Recommended |
|-----------|-------------------|-------------|
| **Operating System (Android)** | Android 8.0 (API 26) | Android 12+ |
| **Operating System (iOS)** | iOS 13.0 | iOS 16+ |
| **RAM** | 2 GB | 4 GB+ |
| **Storage** | 80 MB free space | 200 MB free space |
| **Internet Connection** | 3G (for Supabase cloud mode) | 4G/WiFi |
| **Screen Resolution** | 720 × 1280 px | 1080 × 2340 px |
| **Web Browser** | Chrome 100+ / Safari 15+ | Latest version |

### 7.1.2 Development Environment Requirements

| Tool | Version | Purpose |
|------|---------|---------|
| Flutter SDK | ^3.11.5 | Mobile framework |
| Dart SDK | ^3.11.5 | Programming language |
| Android Studio / VS Code | Latest | IDE with Flutter plugin |
| Android SDK Build Tools | API 33+ | Android compilation |
| Xcode | 14+ (macOS only) | iOS compilation |
| Git | 2.x+ | Version control |

---

## 7.2 INSTALLATION & SETUP GUIDE

### 7.2.1 Step 1 — Clone or Download the Project

```bash
# Clone the repository
git clone https://github.com/[your-username]/mancare.git
cd mancare

# Or download and extract the ZIP archive
```

### 7.2.2 Step 2 — Install Flutter Dependencies

```bash
# Install all pub.dev package dependencies
flutter pub get
```

### 7.2.3 Step 3 — Configure Supabase (Optional — Required for Cloud Mode)

The Supabase connection is pre-configured in `lib/core/database/database_service.dart`. The default project is already connected. To use your own Supabase project:

1. Log in to [supabase.com](https://supabase.com) and create a new project.
2. Navigate to **Project Settings → API** and copy your **Project URL** and **anon/public key**.
3. Replace the values in `database_service.dart`:

```dart
static const String targetUrl = 'https://YOUR-PROJECT-ID.supabase.co';
static const String targetAnonKey = 'YOUR_ANON_KEY_HERE';
```

4. Execute the database creation script in Supabase SQL Editor:
   - Open Supabase Dashboard → **SQL Editor**
   - Paste and run the contents of `supabase_schema_mancare.sql`

### 7.2.4 Step 4 — Run the Application

```bash
# Run on Android emulator or connected device
flutter run

# Run on a specific device
flutter run -d [device-id]

# List available devices
flutter devices

# Build release APK for Android
flutter build apk --release

# Build release IPA for iOS (macOS required)
flutter build ipa --release
```

### 7.2.5 Step 5 — First Launch

On first launch, Mancare will:
1. Initialize the `DatabaseService` singleton.
2. Attempt to connect to Supabase using the configured URL and anon key.
3. If Supabase connection succeeds: activate **Cloud Mode** (`SupabaseDatabase`).
4. If Supabase connection fails: activate **Offline Mode** (`LocalDatabase`).
5. Check for an existing saved session. If none found, display the **Login Screen**.

---

## 7.3 HOSPITAL ADMINISTRATOR USER MANUAL

### 7.3.1 Hospital Registration (First-Time Setup)

1. On the Login Screen, tap **"Register Hospital"**.
2. Complete the registration form:
   - **Hospital Name:** Full official name of the hospital or clinic
   - **Hospital Type:** Select from General, Specialist, Clinic, or Teaching
   - **Address:** Full physical address
   - **Phone Number:** Contact number with country code
   - **Email:** Administrator's official email address
   - **License Number:** Official medical facility license number
   - **Admin Name:** Full name of the responsible administrator
   - **Admin Email:** Email for admin login (may differ from hospital email)
   - **Password:** Create a secure login password (minimum 6 characters)
3. Tap **"Register"**. Supabase will send a confirmation email to the Admin Email address.
4. Open the confirmation email and click the verification link.
5. Return to the app and log in with your Admin Email and Password.

> **Important:** Email verification is required before the administrator can log in. If the confirmation email is not received, check your spam/junk folder.

### 7.3.2 Adding Doctors

1. From the Admin Dashboard, tap the **"Doctors"** tab.
2. Tap the **"+"** floating action button.
3. Complete the doctor registration form:
   - Name, Email, Phone, Gender
   - Specialization (e.g., Cardiology, Pediatrics, General Practice)
   - Qualification (e.g., MBBS, MD, FMCP)
   - License Number
   - Department
   - Years of Experience
   - Consultation Fee (₦)
   - Biography (optional professional summary)
   - Create a login Password for the doctor
4. Tap **"Save Doctor"**.

The registered doctor can now log in using their Email and the assigned Password.

### 7.3.3 Adding Nurses

1. From the Admin Dashboard, tap the **"Nurses"** tab.
2. Tap the **"+"** floating action button.
3. Fill in: Name, Email, Phone, Gender, Qualification, Department, Shift (Morning/Afternoon/Night), Specialization, Years of Experience.
4. Tap **"Save Nurse"**.

### 7.3.4 Registering Patients

1. From the Admin Dashboard, tap the **"Patients"** tab.
2. Tap the **"+"** floating action button.
3. Complete the patient registration form:
   - Personal: Name, Email, Phone, Date of Birth, Gender
   - Medical: Blood Group, Allergies, Medical History
   - Contact: Address, Emergency Contact Number
   - Insurance: Insurance Number (optional)
   - Account: Create a login Password for the patient
4. Tap **"Save Patient"**.

### 7.3.5 Managing Appointments

1. Navigate to the **"Appointments"** tab.
2. To add a new appointment, tap **"+"**.
3. Select: Patient (from dropdown), Doctor (from dropdown), Date, Time Slot.
4. Add appointment notes if relevant.
5. To update an appointment status: Tap the appointment card → select new status (Approved / Completed / Cancelled).

### 7.3.6 Recording Treatments

1. Navigate to the **"Treatments"** tab.
2. Tap **"+"** to record a new treatment.
3. Select: Patient, Doctor, optionally link to an existing Appointment.
4. Enter: Diagnosis (required), Treatment Plan (required), Notes (optional).
5. Tap **"Save Treatment"**.

### 7.3.7 Creating Bills

1. Navigate to the **"Billing"** tab.
2. Tap **"+"** to create a new bill.
3. Select the Patient and optionally link to an Appointment.
4. Add billing line items (service name, quantity, unit price).
5. Apply a discount if applicable (fixed amount).
6. Review the Net Amount and tap **"Save Bill"**.
7. When payment is received, tap **"Mark as Paid"** and select the payment method.

### 7.3.8 Viewing Reports

1. Navigate to the **"Reports"** section within the Dashboard Overview tab.
2. The Reports Dashboard displays:
   - Total registered patients, doctors, nurses
   - Total appointments with status breakdown (pending/approved/completed/cancelled)
   - Monthly revenue collected and outstanding payments
   - Top doctors by appointment volume
   - Department workload distribution

---

## 7.4 DOCTOR USER MANUAL

### 7.4.1 Doctor Login

1. Open the Mancare app.
2. Enter your **Email** (as registered by the hospital administrator).
3. Enter your **Password** (as assigned by the administrator).
4. Tap **"Login"**. You will be directed to the **Doctor Dashboard**.

### 7.4.2 Navigating the Doctor Dashboard

The Doctor Dashboard displays:
- **Your Profile Card:** Name, specialization, consultation fee.
- **Today's Appointments:** List of appointments scheduled for today.
- **Patient Panel:** All patients registered at your hospital.
- **Statistics:** Total patients seen, monthly appointments, pending count.

### 7.4.3 Managing Appointments

- View all appointments filtered by date or status.
- Approve pending appointments by tapping the appointment card and selecting **"Approve"**.
- Mark an appointment as completed after the consultation: select **"Mark Completed"**.

### 7.4.4 Recording a Treatment

1. From the Doctor Dashboard, tap **"Record Treatment"** (or the treatment icon on a patient card).
2. Select the Patient from the dropdown.
3. Optionally link to an existing appointment.
4. Enter your clinical **Diagnosis** and **Treatment Plan**.
5. Add supplementary **Notes** if required.
6. Tap **"Save"**.

### 7.4.5 Issuing a Prescription

1. Tap **"Issue Prescription"** from the dashboard or patient panel.
2. Select the Patient and the linked Treatment.
3. Enter: Medication Name, Dosage, Frequency, Duration, Administration Instructions.
4. Tap **"Save Prescription"**.

### 7.4.6 Viewing Patient Medical Records

1. Tap on any patient card in the Patient Panel.
2. The **Patient Medical Records Screen** displays:
   - Patient demographic summary (blood group, allergies, medical history)
   - All appointments for this patient
   - All treatment records with diagnoses and treatment plans
   - All prescriptions with full medication details

---

## 7.5 PATIENT USER MANUAL

### 7.5.1 Patient Login

1. Open the Mancare app.
2. Enter your **Email** (as registered by the hospital).
3. Enter your **Password** (as assigned by the administrator at registration).
4. Tap **"Login"**. You will be directed to the **Patient Dashboard**.

### 7.5.2 Patient Dashboard Overview

The Patient Dashboard displays:
- **Health Summary Card:** Your blood group, known allergies, and age.
- **Upcoming Appointment:** Your next scheduled appointment with doctor details.
- **Recent Prescriptions:** Your most recent medication prescriptions.
- **Quick Action Buttons:** "Book Appointment" and "View Records".

### 7.5.3 Booking an Appointment

1. Tap **"Book Appointment"** from the dashboard.
2. **Step 1 — Select Doctor:** Browse the list of available doctors. Each card shows the doctor's name, specialization, and consultation fee. Tap the doctor you wish to see.
3. **Step 2 — Select Date:** Use the calendar picker to select your preferred appointment date.
4. **Step 3 — Select Time Slot:** Choose an available time slot (Morning, Afternoon, or Evening).
5. Review the booking summary and tap **"Confirm Appointment"**.
6. Your appointment will appear with **"Pending"** status, awaiting approval from the hospital administrator.

### 7.5.4 Viewing Medical Records

1. Tap **"View Records"** from the dashboard, or navigate to the Records section.
2. Browse your complete medical history including:
   - All past and upcoming appointments with status indicators
   - All treatment records: diagnosis, treatment plan, and notes from your doctor
   - All prescriptions with medication names, dosages, and instructions

---

## 7.6 SUPABASE BACKEND DEPLOYMENT GUIDE

### 7.6.1 Create a Supabase Project

1. Navigate to [supabase.com](https://supabase.com) and create an account.
2. Click **"New Project"** and enter:
   - Project Name: `mancare`
   - Database Password: (choose a strong password)
   - Region: Select closest to your users (e.g., EU West for West Africa)
3. Wait for the project to initialize (~2 minutes).

### 7.6.2 Execute the Database Schema

1. In your Supabase project dashboard, navigate to **SQL Editor**.
2. Click **"New Query"**.
3. Open the file `supabase_schema_mancare.sql` from the project root.
4. Copy the entire SQL content and paste it into the SQL Editor.
5. Click **"Run"**. All 8 tables will be created with RLS policies and indexes.

### 7.6.3 Configure Authentication Settings

1. Navigate to **Authentication → Settings**.
2. Under **Email Auth**, ensure "Enable Email Signup" is **ON**.
3. For development/testing: Set "Confirm Email" to **OFF** to skip email verification.
4. For production: Keep "Confirm Email" **ON** and configure your SMTP email server.

### 7.6.4 Retrieve API Credentials

1. Navigate to **Project Settings → API**.
2. Copy:
   - **Project URL:** `https://[your-project-id].supabase.co`
   - **anon/public key:** `eyJ...` (long JWT string)
3. Paste these into `lib/core/database/database_service.dart`.

### 7.6.5 Production Deployment Checklist

- [ ] Email verification enabled for hospital admin accounts
- [ ] Strong database password set
- [ ] RLS policies reviewed and tightened for production
- [ ] Flutter release build created (`flutter build apk --release`)
- [ ] App signed with production keystore (Android)
- [ ] Supabase project upgraded from Free tier if expecting >500MB data or >50K monthly active users

---

## 7.7 CHAPTER SUMMARY

This chapter provided complete operational guidance for all three user roles of the Mancare system, covering device requirements, installation procedures, the first-time hospital registration workflow, role-specific step-by-step operational manuals (Administrator, Doctor, Patient), and a comprehensive Supabase cloud backend deployment guide. Following these instructions, any hospital facility can independently deploy and operate the Mancare system with zero additional technical support.
