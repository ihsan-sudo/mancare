# APPENDIX A: DATABASE SCHEMA

---

## A.1 COMPLETE SUPABASE/POSTGRESQL DATABASE CREATION SCRIPT

The following SQL script creates the complete Mancare database schema in Supabase PostgreSQL. Execute this script in the Supabase Dashboard → SQL Editor.

```sql
-- ==========================================
-- MANCARE HOSPITAL MANAGEMENT SYSTEM
-- DATABASE SCHEMA v1.0
-- ==========================================

-- Drop existing tables if recreating (order respects FK dependencies)
DROP TABLE IF EXISTS public.billing CASCADE;
DROP TABLE IF EXISTS public.prescriptions CASCADE;
DROP TABLE IF EXISTS public.treatments CASCADE;
DROP TABLE IF EXISTS public.appointments CASCADE;
DROP TABLE IF EXISTS public.patients CASCADE;
DROP TABLE IF EXISTS public.nurses CASCADE;
DROP TABLE IF EXISTS public.doctors CASCADE;
DROP TABLE IF EXISTS public.hospitals CASCADE;

-- ==========================================
-- 1. HOSPITALS TABLE
-- ==========================================
CREATE TABLE public.hospitals (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    address TEXT NOT NULL,
    phone TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    license_number TEXT NOT NULL,
    type TEXT NOT NULL,               -- General, Specialist, Clinic, Teaching
    admin_name TEXT NOT NULL,
    admin_email TEXT NOT NULL UNIQUE,
    registration_date TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

ALTER TABLE public.hospitals ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to hospitals"
    ON public.hospitals FOR ALL USING (true);

-- ==========================================
-- 2. DOCTORS TABLE
-- ==========================================
CREATE TABLE public.doctors (
    id TEXT PRIMARY KEY,
    hospital_id TEXT NOT NULL REFERENCES public.hospitals(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone TEXT NOT NULL,
    gender TEXT NOT NULL,
    specialization TEXT NOT NULL,
    qualification TEXT NOT NULL,
    license_number TEXT NOT NULL,
    department TEXT NOT NULL,
    years_of_experience INTEGER NOT NULL DEFAULT 0,
    consultation_fee NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    bio TEXT NOT NULL DEFAULT '',
    availability_hours JSONB NOT NULL DEFAULT '{}'::jsonb
);

ALTER TABLE public.doctors ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to doctors"
    ON public.doctors FOR ALL USING (true);

-- ==========================================
-- 3. NURSES TABLE
-- ==========================================
CREATE TABLE public.nurses (
    id TEXT PRIMARY KEY,
    hospital_id TEXT NOT NULL REFERENCES public.hospitals(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone TEXT NOT NULL,
    gender TEXT NOT NULL,
    qualification TEXT NOT NULL,
    department TEXT NOT NULL,
    shift TEXT NOT NULL,              -- Morning, Afternoon, Night
    specialization TEXT NOT NULL,
    years_of_experience INTEGER NOT NULL DEFAULT 0
);

ALTER TABLE public.nurses ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to nurses"
    ON public.nurses FOR ALL USING (true);

-- ==========================================
-- 4. PATIENTS TABLE
-- ==========================================
CREATE TABLE public.patients (
    id TEXT PRIMARY KEY,
    hospital_id TEXT NOT NULL REFERENCES public.hospitals(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone TEXT NOT NULL,
    date_of_birth DATE NOT NULL,
    gender TEXT NOT NULL,
    blood_group TEXT NOT NULL,        -- A+, A-, B+, B-, AB+, AB-, O+, O-
    address TEXT NOT NULL,
    emergency_contact TEXT NOT NULL,
    allergies TEXT NOT NULL DEFAULT '',
    medical_history TEXT NOT NULL DEFAULT '',
    insurance_number TEXT NOT NULL DEFAULT ''
);

ALTER TABLE public.patients ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to patients"
    ON public.patients FOR ALL USING (true);

-- ==========================================
-- 5. APPOINTMENTS TABLE
-- ==========================================
CREATE TABLE public.appointments (
    id TEXT PRIMARY KEY,
    hospital_id TEXT NOT NULL REFERENCES public.hospitals(id) ON DELETE CASCADE,
    patient_id TEXT NOT NULL REFERENCES public.patients(id) ON DELETE CASCADE,
    doctor_id TEXT NOT NULL REFERENCES public.doctors(id) ON DELETE CASCADE,
    appointment_date TIMESTAMPTZ NOT NULL,
    time_slot TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending',  -- pending, approved, completed, cancelled
    notes TEXT NOT NULL DEFAULT ''
);

ALTER TABLE public.appointments ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to appointments"
    ON public.appointments FOR ALL USING (true);

-- ==========================================
-- 6. TREATMENTS TABLE (Medical Records)
-- ==========================================
CREATE TABLE public.treatments (
    id TEXT PRIMARY KEY,
    hospital_id TEXT NOT NULL REFERENCES public.hospitals(id) ON DELETE CASCADE,
    appointment_id TEXT REFERENCES public.appointments(id) ON DELETE SET NULL,
    patient_id TEXT NOT NULL REFERENCES public.patients(id) ON DELETE CASCADE,
    doctor_id TEXT NOT NULL REFERENCES public.doctors(id) ON DELETE CASCADE,
    diagnosis TEXT NOT NULL,
    treatment_plan TEXT NOT NULL DEFAULT '',
    notes TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

ALTER TABLE public.treatments ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to treatments"
    ON public.treatments FOR ALL USING (true);

-- ==========================================
-- 7. PRESCRIPTIONS TABLE
-- ==========================================
CREATE TABLE public.prescriptions (
    id TEXT PRIMARY KEY,
    hospital_id TEXT NOT NULL REFERENCES public.hospitals(id) ON DELETE CASCADE,
    treatment_id TEXT REFERENCES public.treatments(id) ON DELETE CASCADE,
    patient_id TEXT NOT NULL REFERENCES public.patients(id) ON DELETE CASCADE,
    doctor_id TEXT NOT NULL REFERENCES public.doctors(id) ON DELETE CASCADE,
    medication_name TEXT NOT NULL DEFAULT '',
    dosage TEXT NOT NULL DEFAULT '',
    frequency TEXT NOT NULL DEFAULT '',
    duration TEXT NOT NULL DEFAULT '',
    instructions TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    medications JSONB NOT NULL DEFAULT '[]'::jsonb,  -- legacy multi-drug support
    notes TEXT NOT NULL DEFAULT ''
);

ALTER TABLE public.prescriptions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to prescriptions"
    ON public.prescriptions FOR ALL USING (true);

-- ==========================================
-- 8. BILLING TABLE
-- ==========================================
CREATE TABLE public.billing (
    id TEXT PRIMARY KEY,
    hospital_id TEXT NOT NULL REFERENCES public.hospitals(id) ON DELETE CASCADE,
    appointment_id TEXT REFERENCES public.appointments(id) ON DELETE SET NULL,
    patient_id TEXT NOT NULL REFERENCES public.patients(id) ON DELETE CASCADE,
    total_amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    discount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    net_amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    payment_status TEXT NOT NULL DEFAULT 'unpaid',   -- unpaid, paid
    payment_method TEXT,                              -- Cash, Card, Bank Transfer, Insurance
    billing_items JSONB NOT NULL DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

ALTER TABLE public.billing ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to billing"
    ON public.billing FOR ALL USING (true);

-- ==========================================
-- 9. PERFORMANCE INDEXES
-- ==========================================
CREATE INDEX IF NOT EXISTS idx_doctors_hospital    ON public.doctors(hospital_id);
CREATE INDEX IF NOT EXISTS idx_nurses_hospital     ON public.nurses(hospital_id);
CREATE INDEX IF NOT EXISTS idx_patients_hospital   ON public.patients(hospital_id);
CREATE INDEX IF NOT EXISTS idx_appointments_hospital ON public.appointments(hospital_id);
CREATE INDEX IF NOT EXISTS idx_appointments_doctor ON public.appointments(doctor_id);
CREATE INDEX IF NOT EXISTS idx_appointments_patient ON public.appointments(patient_id);
CREATE INDEX IF NOT EXISTS idx_treatments_hospital ON public.treatments(hospital_id);
CREATE INDEX IF NOT EXISTS idx_treatments_patient  ON public.treatments(patient_id);
CREATE INDEX IF NOT EXISTS idx_prescriptions_hospital ON public.prescriptions(hospital_id);
CREATE INDEX IF NOT EXISTS idx_prescriptions_patient ON public.prescriptions(patient_id);
CREATE INDEX IF NOT EXISTS idx_billing_hospital    ON public.billing(hospital_id);
CREATE INDEX IF NOT EXISTS idx_billing_patient     ON public.billing(patient_id);
```

---

## A.2 DATABASE TABLE FIELD SUMMARY

### A.2.1 hospitals
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | TEXT | PRIMARY KEY | Prefixed ID: `hosp-{timestamp}` |
| `name` | TEXT | NOT NULL | Official hospital name |
| `address` | TEXT | NOT NULL | Physical address |
| `phone` | TEXT | NOT NULL | Contact number |
| `email` | TEXT | NOT NULL, UNIQUE | Hospital contact email |
| `license_number` | TEXT | NOT NULL | Medical facility license |
| `type` | TEXT | NOT NULL | General / Specialist / Clinic / Teaching |
| `admin_name` | TEXT | NOT NULL | Administrator full name |
| `admin_email` | TEXT | NOT NULL, UNIQUE | Admin login email |
| `registration_date` | TIMESTAMPTZ | DEFAULT NOW() | Registration timestamp |

### A.2.2 doctors
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | TEXT | PRIMARY KEY | Prefixed ID: `doc-{timestamp}` |
| `hospital_id` | TEXT | FK → hospitals, CASCADE | Parent hospital |
| `name` | TEXT | NOT NULL | Doctor full name |
| `email` | TEXT | NOT NULL | Login email |
| `specialization` | TEXT | NOT NULL | Medical specialty |
| `qualification` | TEXT | NOT NULL | Academic qualification |
| `department` | TEXT | NOT NULL | Hospital department |
| `consultation_fee` | NUMERIC(12,2) | DEFAULT 0 | Fee per consultation |
| `availability_hours` | JSONB | DEFAULT `{}` | Day-by-day time slots |

### A.2.3 patients
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | TEXT | PRIMARY KEY | Prefixed ID: `pat-{timestamp}` |
| `hospital_id` | TEXT | FK → hospitals, CASCADE | Registered hospital |
| `date_of_birth` | DATE | NOT NULL | Patient DOB |
| `blood_group` | TEXT | NOT NULL | Blood type: A+, O-, etc. |
| `allergies` | TEXT | DEFAULT '' | Known allergies |
| `medical_history` | TEXT | DEFAULT '' | Chronic conditions history |
| `insurance_number` | TEXT | DEFAULT '' | Insurance policy number |

### A.2.4 appointments
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | TEXT | PRIMARY KEY | Prefixed ID: `apt-{timestamp}` |
| `patient_id` | TEXT | FK → patients, CASCADE | Booked patient |
| `doctor_id` | TEXT | FK → doctors, CASCADE | Assigned doctor |
| `appointment_date` | TIMESTAMPTZ | NOT NULL | Scheduled date/time |
| `time_slot` | TEXT | NOT NULL | e.g., "9:00 AM - 10:00 AM" |
| `status` | TEXT | DEFAULT 'pending' | pending/approved/completed/cancelled |

### A.2.5 billing
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | TEXT | PRIMARY KEY | Prefixed ID: `bill-{timestamp}` |
| `total_amount` | NUMERIC(12,2) | NOT NULL | Sum before discount |
| `discount` | NUMERIC(12,2) | DEFAULT 0 | Discount amount |
| `net_amount` | NUMERIC(12,2) | NOT NULL | `total_amount - discount` |
| `payment_status` | TEXT | DEFAULT 'unpaid' | unpaid / paid |
| `payment_method` | TEXT | NULL | Cash/Card/Bank Transfer/Insurance |
| `billing_items` | JSONB | DEFAULT `[]` | Array of line item objects |
