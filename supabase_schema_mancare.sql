-- MANCARE HEALTH HOSPITAL MANAGEMENT SYSTEM
-- Database Schema for Supabase (PostgreSQL)

-- ==========================================
-- 0. CLEANUP & TRIGGER DISABLING COMMANDS 
-- (Drops old trigger and tables cleanly to avoid datatype/relation errors)
-- ==========================================
-- Drop the trigger from auth.users that attempts to write to dropped public.users table
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_user();

DROP TABLE IF EXISTS public.billing CASCADE;
DROP TABLE IF EXISTS public.prescriptions CASCADE;
DROP TABLE IF EXISTS public.treatments CASCADE;
DROP TABLE IF EXISTS public.appointments CASCADE;
DROP TABLE IF EXISTS public.patients CASCADE;
DROP TABLE IF EXISTS public.nurses CASCADE;
DROP TABLE IF EXISTS public.doctors CASCADE;
DROP TABLE IF EXISTS public.hospitals CASCADE;
DROP TABLE IF EXISTS public.departments CASCADE;
DROP TABLE IF EXISTS public.users CASCADE;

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
    type TEXT NOT NULL, -- e.g. General, Specialist, Clinic, Teaching
    admin_name TEXT NOT NULL,
    admin_email TEXT NOT NULL UNIQUE,
    registration_date TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Enable RLS for Hospitals
ALTER TABLE public.hospitals ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to hospitals" ON public.hospitals FOR ALL USING (true);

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

-- Enable RLS for Doctors
ALTER TABLE public.doctors ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to doctors" ON public.doctors FOR ALL USING (true);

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
    shift TEXT NOT NULL, -- Morning, Afternoon, Night
    specialization TEXT NOT NULL,
    years_of_experience INTEGER NOT NULL DEFAULT 0
);

-- Enable RLS for Nurses
ALTER TABLE public.nurses ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to nurses" ON public.nurses FOR ALL USING (true);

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
    blood_group TEXT NOT NULL,
    address TEXT NOT NULL,
    emergency_contact TEXT NOT NULL,
    allergies TEXT NOT NULL DEFAULT '',
    medical_history TEXT NOT NULL DEFAULT '',
    insurance_number TEXT NOT NULL DEFAULT ''
);

-- Enable RLS for Patients
ALTER TABLE public.patients ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to patients" ON public.patients FOR ALL USING (true);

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
    status TEXT NOT NULL DEFAULT 'pending', -- pending, approved, completed, cancelled
    notes TEXT NOT NULL DEFAULT ''
);

-- Enable RLS for Appointments
ALTER TABLE public.appointments ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to appointments" ON public.appointments FOR ALL USING (true);

-- ==========================================
-- 6. TREATMENTS TABLE (Medical Records)
-- ==========================================
CREATE TABLE public.treatments (
    id TEXT PRIMARY KEY,
    hospital_id TEXT NOT NULL REFERENCES public.hospitals(id) ON DELETE CASCADE,
    appointment_id TEXT REFERENCES public.appointments(id) ON DELETE SET NULL, -- References appointments
    patient_id TEXT NOT NULL REFERENCES public.patients(id) ON DELETE CASCADE,
    doctor_id TEXT NOT NULL REFERENCES public.doctors(id) ON DELETE CASCADE,
    diagnosis TEXT NOT NULL,
    treatment_plan TEXT NOT NULL DEFAULT '', -- Added to match Flutter Model
    notes TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()) -- Changed to created_at to match Flutter model
);

-- Enable RLS for Treatments
ALTER TABLE public.treatments ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to treatments" ON public.treatments FOR ALL USING (true);

-- ==========================================
-- 7. PRESCRIPTIONS TABLE
-- ==========================================
CREATE TABLE public.prescriptions (
    id TEXT PRIMARY KEY,
    hospital_id TEXT NOT NULL REFERENCES public.hospitals(id) ON DELETE CASCADE,
    treatment_id TEXT REFERENCES public.treatments(id) ON DELETE CASCADE,
    patient_id TEXT NOT NULL REFERENCES public.patients(id) ON DELETE CASCADE,
    doctor_id TEXT NOT NULL REFERENCES public.doctors(id) ON DELETE CASCADE,
    medication_name TEXT NOT NULL DEFAULT '', -- Added to match Flutter model
    dosage TEXT NOT NULL DEFAULT '',          -- Added to match Flutter model
    frequency TEXT NOT NULL DEFAULT '',       -- Added to match Flutter model
    duration TEXT NOT NULL DEFAULT '',        -- Added to match Flutter model
    instructions TEXT NOT NULL DEFAULT '',     -- Added to match Flutter model
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()), -- Changed to created_at to match Flutter model
    medications JSONB NOT NULL DEFAULT '[]'::jsonb, -- Kept for backward compatibility
    notes TEXT NOT NULL DEFAULT ''
);

-- Enable RLS for Prescriptions
ALTER TABLE public.prescriptions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to prescriptions" ON public.prescriptions FOR ALL USING (true);

-- ==========================================
-- 8. BILLING TABLE
-- ==========================================
CREATE TABLE public.billing (
    id TEXT PRIMARY KEY,
    hospital_id TEXT NOT NULL REFERENCES public.hospitals(id) ON DELETE CASCADE,
    appointment_id TEXT REFERENCES public.appointments(id) ON DELETE SET NULL, -- Made nullable and referenced to appointments
    patient_id TEXT NOT NULL REFERENCES public.patients(id) ON DELETE CASCADE,
    total_amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    discount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    net_amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    payment_status TEXT NOT NULL DEFAULT 'unpaid', -- unpaid, paid
    payment_method TEXT, -- Cash, Card, Bank Transfer, Insurance
    billing_items JSONB NOT NULL DEFAULT '[]'::jsonb, -- Array of billing line items
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Enable RLS for Billing
ALTER TABLE public.billing ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow read/write access to billing" ON public.billing FOR ALL USING (true);

-- ==========================================
-- 9. PERFORMANCE INDEXES
-- ==========================================
CREATE INDEX IF NOT EXISTS idx_doctors_hospital ON public.doctors(hospital_id);
CREATE INDEX IF NOT EXISTS idx_nurses_hospital ON public.nurses(hospital_id);
CREATE INDEX IF NOT EXISTS idx_patients_hospital ON public.patients(hospital_id);
CREATE INDEX IF NOT EXISTS idx_appointments_hospital ON public.appointments(hospital_id);
CREATE INDEX IF NOT EXISTS idx_treatments_hospital ON public.treatments(hospital_id);
CREATE INDEX IF NOT EXISTS idx_prescriptions_hospital ON public.prescriptions(hospital_id);
CREATE INDEX IF NOT EXISTS idx_billing_hospital ON public.billing(hospital_id);
