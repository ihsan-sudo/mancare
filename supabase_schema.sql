-- HEALTH CARE MANAGEMENT SYSTEM
-- Database Schema for Supabase (PostgreSQL)
-- Based on the Project Proposal for Department of Computer Science, Jigawa State Polytechnic

-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- 1. DEPARTMENTS TABLE
create table public.departments (
    id uuid primary key default uuid_generate_v4(),
    name varchar(255) not null unique,
    description text,
    created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS for Departments
alter table public.departments enable row level security;
create policy "Allow public read access to departments" on public.departments for select using (true);
create policy "Allow admins to modify departments" on public.departments for all using (
    exists (
        select 1 from public.users
        where users.id = auth.uid() and users.role = 'admin'
    )
);

-- 2. USERS TABLE (Extends Supabase Auth)
create table public.users (
    id uuid primary key references auth.users on delete cascade,
    email varchar(255) not null unique,
    name varchar(255) not null,
    role varchar(50) not null check (role in ('admin', 'doctor', 'patient')),
    created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS for Users
alter table public.users enable row level security;
create policy "Allow users to read their own data" on public.users for select using (auth.uid() = id);
create policy "Allow doctors and admins to view all users" on public.users for select using (
    exists (
        select 1 from public.users current_user
        where current_user.id = auth.uid() and current_user.role in ('admin', 'doctor')
    )
);
create policy "Allow system/users to create their own record" on public.users for insert with check (auth.uid() = id);
create policy "Allow users to update their own profile" on public.users for update using (auth.uid() = id);

-- 3. DOCTORS TABLE
create table public.doctors (
    id uuid primary key default uuid_generate_v4(),
    user_id uuid not null references public.users(id) on delete cascade unique,
    department_id uuid references public.departments(id) on delete set null,
    specialization varchar(255) not null,
    bio text,
    availability_hours jsonb, -- e.g., {"Monday": ["09:00-12:00", "14:00-17:00"]}
    created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS for Doctors
alter table public.doctors enable row level security;
create policy "Allow public read access to doctors" on public.doctors for select using (true);
create policy "Allow doctors to edit their own profile" on public.doctors for update using (
    auth.uid() = user_id
);
create policy "Allow admins to manage all doctors" on public.doctors for all using (
    exists (
        select 1 from public.users where users.id = auth.uid() and users.role = 'admin'
    )
);

-- 4. PATIENTS TABLE
create table public.patients (
    id uuid primary key default uuid_generate_v4(),
    user_id uuid not null references public.users(id) on delete cascade unique,
    date_of_birth date not null,
    gender varchar(20) not null check (gender in ('Male', 'Female', 'Other')),
    blood_group varchar(10),
    phone varchar(50) not null,
    address text not null,
    emergency_contact varchar(100),
    created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS for Patients
alter table public.patients enable row level security;
create policy "Allow patients to read/write their own records" on public.patients for all using (
    auth.uid() = user_id
);
create policy "Allow doctors and admins to view all patients" on public.patients for select using (
    exists (
        select 1 from public.users where users.id = auth.uid() and users.role in ('admin', 'doctor')
    )
);
create policy "Allow admins to manage patients" on public.patients for all using (
    exists (
        select 1 from public.users where users.id = auth.uid() and users.role = 'admin'
    )
);

-- 5. APPOINTMENTS TABLE
create table public.appointments (
    id uuid primary key default uuid_generate_v4(),
    patient_id uuid not null references public.patients(id) on delete cascade,
    doctor_id uuid not null references public.doctors(id) on delete cascade,
    appointment_date date not null,
    time_slot varchar(50) not null,
    status varchar(50) not null default 'pending' check (status in ('pending', 'approved', 'completed', 'cancelled')),
    notes text,
    created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS for Appointments
alter table public.appointments enable row level security;
create policy "Allow patients to view/create/edit their own appointments" on public.appointments for all using (
    exists (
        select 1 from public.patients
        where patients.id = appointments.patient_id and patients.user_id = auth.uid()
    )
);
create policy "Allow doctors to view/update appointments assigned to them" on public.appointments for all using (
    exists (
        select 1 from public.doctors
        where doctors.id = appointments.doctor_id and doctors.user_id = auth.uid()
    )
);
create policy "Allow admins full access to appointments" on public.appointments for all using (
    exists (
        select 1 from public.users where users.id = auth.uid() and users.role = 'admin'
    )
);

-- 6. TREATMENTS TABLE (Medical Records)
create table public.treatments (
    id uuid primary key default uuid_generate_v4(),
    appointment_id uuid references public.appointments(id) on delete set null,
    patient_id uuid not null references public.patients(id) on delete cascade,
    doctor_id uuid not null references public.doctors(id) on delete cascade,
    diagnosis text not null,
    treatment_plan text not null,
    notes text,
    created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS for Treatments
alter table public.treatments enable row level security;
create policy "Allow patients to view their own treatments" on public.treatments for select using (
    exists (
        select 1 from public.patients
        where patients.id = treatments.patient_id and patients.user_id = auth.uid()
    )
);
create policy "Allow doctors to manage treatments they created" on public.treatments for all using (
    exists (
        select 1 from public.doctors
        where doctors.id = treatments.doctor_id and doctors.user_id = auth.uid()
    )
);
create policy "Allow admins full access to treatments" on public.treatments for all using (
    exists (
        select 1 from public.users where users.id = auth.uid() and users.role = 'admin'
    )
);

-- 7. PRESCRIPTIONS TABLE
create table public.prescriptions (
    id uuid primary key default uuid_generate_v4(),
    treatment_id uuid references public.treatments(id) on delete cascade,
    patient_id uuid not null references public.patients(id) on delete cascade,
    doctor_id uuid not null references public.doctors(id) on delete cascade,
    medication_name varchar(255) not null,
    dosage varchar(100) not null,     -- e.g., "500mg" or "1 tablet"
    frequency varchar(100) not null,  -- e.g., "Twice daily" or "Every 8 hours"
    duration varchar(100) not null,   -- e.g., "7 days" or "1 month"
    instructions text,                -- e.g., "Take after meals"
    created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS for Prescriptions
alter table public.prescriptions enable row level security;
create policy "Allow patients to view their own prescriptions" on public.prescriptions for select using (
    exists (
        select 1 from public.patients
        where patients.id = prescriptions.patient_id and patients.user_id = auth.uid()
    )
);
create policy "Allow doctors to manage prescriptions they wrote" on public.prescriptions for all using (
    exists (
        select 1 from public.doctors
        where doctors.id = prescriptions.doctor_id and doctors.user_id = auth.uid()
    )
);
create policy "Allow admins full access to prescriptions" on public.prescriptions for all using (
    exists (
        select 1 from public.users where users.id = auth.uid() and users.role = 'admin'
    )
);

-- 8. BILLING TABLE
create table public.billing (
    id uuid primary key default uuid_generate_v4(),
    appointment_id uuid references public.appointments(id) on delete set null,
    patient_id uuid not null references public.patients(id) on delete cascade,
    total_amount decimal(10, 2) not null,
    discount decimal(10, 2) default 0.00,
    net_amount decimal(10, 2) not null,
    payment_status varchar(50) not null default 'unpaid' check (payment_status in ('unpaid', 'paid')),
    payment_method varchar(100), -- e.g., "Cash", "Card", "Transfer"
    billing_items jsonb not null, -- e.g., [{"item": "Consultation Fee", "cost": 50.00}]
    created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS for Billing
alter table public.billing enable row level security;
create policy "Allow patients to view their own bills" on public.billing for select using (
    exists (
        select 1 from public.patients
        where patients.id = billing.patient_id and patients.user_id = auth.uid()
    )
);
create policy "Allow doctors to view billing for transparency" on public.billing for select using (
    exists (
        select 1 from public.users where users.id = auth.uid() and users.role = 'doctor'
    )
);
create policy "Allow admins full access to billing" on public.billing for all using (
    exists (
        select 1 from public.users where users.id = auth.uid() and users.role = 'admin'
    )
);

-- AUTOMATIC PROFILE TRIGGERS
-- Create public.users entry when a new auth.users account is created
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.users (id, email, name, role)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'name', 'New User'),
    coalesce(new.raw_user_meta_data->>'role', 'patient')
  );
  return new;
end;
$$ language plpgsql security definer;

create or replace trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
