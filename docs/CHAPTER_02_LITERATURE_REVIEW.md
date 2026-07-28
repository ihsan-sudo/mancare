# CHAPTER 2: LITERATURE REVIEW

---

## 2.1 OVERVIEW OF HOSPITAL MANAGEMENT SYSTEMS

A Hospital Management System (HMS) is a comprehensive information management platform that integrates, digitizes, and automates the administrative, financial, and clinical workflows of a healthcare facility. The scope of an HMS typically encompasses patient registration, appointment scheduling, doctor and staff management, electronic medical record (EMR) keeping, prescription management, billing and financial accounting, laboratory result tracking, pharmacy inventory, and performance reporting.

The evolution of HMS platforms spans several decades. First-generation systems, deployed in the 1970s and 1980s, were centralized mainframe-based platforms used exclusively by large teaching hospitals and government health ministries. These systems were expensive, non-interoperable, and required specialized IT staff for operation. Second-generation systems, emerging in the 1990s and early 2000s, shifted to client-server architectures using Microsoft Windows desktop applications with local SQL Server or Oracle database backends. While more accessible, these systems remained tethered to fixed workstations and required significant local IT infrastructure.

The third generation — representing the current state of the art — is characterized by cloud-native, API-first, and mobile-accessible architectures. Modern HMS platforms are deployed as Software-as-a-Service (SaaS) solutions accessible from any web browser or mobile device, with real-time multi-user data synchronization, AI-assisted diagnostic support, and telehealth integration. Leading examples include Epic Systems, Cerner PowerChart, Meditech Expanse, and OpenMRS.

However, these enterprise-grade platforms are prohibitively expensive for small and medium-sized hospitals in developing economies. A mid-tier Epic deployment can cost between $50,000 and $500,000 in initial licensing and implementation fees, with ongoing maintenance subscriptions of tens of thousands of dollars annually — entirely beyond the budgetary reach of most Nigerian or West African private clinics and district hospitals. This economic reality creates a substantial underserved market for affordable, mobile-first HMS solutions built on open-source technology stacks.

---

## 2.2 REVIEW OF ELECTRONIC HEALTH RECORD (EHR) SYSTEMS

Electronic Health Records (EHRs) represent the core data artifact of any modern HMS. An EHR is a structured, longitudinal digital representation of a patient's complete medical history across one or multiple healthcare providers. EHR systems typically include:

- **Demographic records:** Patient identification, contact information, date of birth, gender, blood group, emergency contacts.
- **Clinical records:** Diagnoses, treatment plans, clinical notes, procedure records, surgical histories.
- **Medication records:** Current and historical prescription lists, dosages, frequencies, allergies, and contraindication flags.
- **Appointment records:** Historical and upcoming consultation bookings, specialist referrals, and procedure schedules.
- **Financial records:** Billing statements, insurance claims, payment histories, and outstanding balances.

The transition from paper-based records to EHR systems has been empirically demonstrated to reduce medication errors by 55-88% (Bates et al., 2001), decrease duplicate diagnostic test ordering by 14% (Overhage et al., 2001), and improve care coordination quality scores by 21% in multi-provider settings (Jha et al., 2009). Despite these documented benefits, EHR adoption remains below 30% among small private healthcare providers in sub-Saharan Africa (WHO, 2016 Digital Health Survey).

Mancare addresses this adoption gap by implementing a mobile-first EHR module that stores complete patient demographic profiles, medical histories, treatment records, diagnoses, and prescription data within a cloud-synchronized Supabase PostgreSQL database — providing core EHR capabilities at zero licensing cost through open-source technology.

---

## 2.3 ROLE-BASED ACCESS CONTROL IN HEALTHCARE IT

Role-Based Access Control (RBAC) is the foundational access management paradigm in enterprise healthcare information systems. Defined formally by the National Institute of Standards and Technology (NIST) in NIST SP 800-53, RBAC assigns system permissions to predefined organizational roles rather than to individual users. Each user is then assigned to one or more roles, inheriting the permissions associated with those roles.

In healthcare contexts, RBAC implementation directly supports compliance with regulatory frameworks including:
- **HIPAA (Health Insurance Portability and Accountability Act):** Mandates that healthcare organizations implement access controls ensuring that electronic protected health information (ePHI) is accessible only to authorized personnel with a legitimate need.
- **HL7 FHIR Standard:** Defines granular resource-level access control for clinical data APIs.
- **Nigeria NHIS Regulations:** Nigeria's National Health Insurance Scheme guidelines require that patient health data be accessible only to authorized clinical and administrative personnel.

Ferreira et al. (2009) demonstrated that RBAC implementation in clinical information systems reduced unauthorized data access incidents by 73% compared to systems without formal access control policies. Smith & Dinev (2011) established a direct correlation between RBAC granularity and physician trust in digital health systems — doctors were 2.4 times more likely to use a system consistently when they were confident that patient records were accessible only to clinically relevant personnel.

Mancare implements a three-tier RBAC model: **Administrator** (full system access), **Doctor** (clinical workflow access scoped to their assigned hospital and patients), and **Patient** (self-service access scoped strictly to their own records). This is enforced both at the Flutter application layer (via role-based widget routing in `main.dart`) and at the database layer via Supabase Row Level Security policies.

---

## 2.4 CLOUD-BASED HEALTHCARE PLATFORMS

Cloud computing has fundamentally transformed the economics and scalability of healthcare IT infrastructure. Cloud-based healthcare platforms offer several critical advantages over traditional on-premise deployments:

- **Elasticity:** Cloud infrastructure automatically scales to accommodate increasing patient volumes, data storage demands, and concurrent user sessions without requiring capital expenditure on physical server hardware.
- **Availability:** Leading cloud platforms (AWS, Google Cloud, Azure) guarantee 99.9%+ uptime SLAs, far exceeding the reliability of hospital-managed on-premise servers.
- **Automatic Backups & Disaster Recovery:** Cloud database providers perform automated point-in-time backups, ensuring clinical data resilience against local hardware failures.
- **Geographic Accessibility:** Cloud-hosted applications are accessible from any internet-connected device globally, enabling multi-site hospital deployments and remote clinical access.
- **Cost Efficiency:** The Pay-as-you-go pricing models of cloud platforms convert large upfront capital expenditures into predictable operational expenses, making sophisticated infrastructure accessible to small healthcare providers.

A 2022 HIMSS Analytics survey found that 83% of healthcare organizations had migrated at least one critical workload to cloud infrastructure, with 61% reporting measurable improvements in data accessibility and 47% reporting cost reductions compared to on-premise alternatives.

Supabase — the cloud backend powering Mancare — is built on top of AWS infrastructure (via Fly.io container deployments), inheriting enterprise-grade availability and data redundancy guarantees. Its open-source nature means that Mancare's database infrastructure can be self-hosted on any cloud provider, avoiding vendor lock-in — a critical consideration for healthcare data sovereignty requirements.

---

## 2.5 MOBILE HEALTHCARE APPLICATIONS (mHEALTH)

Mobile health (mHealth) applications — healthcare services delivered through mobile platforms — have become a central pillar of modern healthcare delivery strategy. The global mHealth market was valued at approximately USD 45.7 billion in 2022 and is projected to grow at a compound annual growth rate (CAGR) of 11.8% through 2030 (Grand View Research, 2023).

Key mHealth application categories relevant to Mancare include:

- **Clinical Decision Support Systems:** Mobile apps providing doctors with diagnostic support, drug interaction checking, and clinical guideline access at the point of care.
- **Patient Engagement Platforms:** Apps enabling patients to book appointments, access medical records, receive prescription reminders, and communicate with healthcare providers.
- **Hospital Workflow Management:** Mobile tools used by nurses and administrative staff to manage patient admissions, bed assignments, task lists, and handover documentation.
- **Telemedicine Platforms:** Video consultation and remote diagnosis applications connecting patients with doctors regardless of geographic location.

Smartphone penetration in Nigeria reached approximately 45% in 2023 (Statista, 2024), with smartphone ownership continuing to grow rapidly among urban healthcare workers. This adoption trajectory creates a viable deployment environment for mobile-first HMS solutions like Mancare, which requires only a smartphone and internet connectivity rather than fixed workstation infrastructure.

---

## 2.6 FLUTTER FRAMEWORK IN HEALTHCARE APP DEVELOPMENT

Google's Flutter framework has emerged as a leading choice for healthcare mobile application development. Flutter's single-codebase cross-platform compilation model — targeting Android, iOS, web, and desktop simultaneously from a single Dart codebase — offers significant practical advantages for healthcare IT teams:

- **Development Efficiency:** A single team maintaining one Dart codebase produces Android and iOS applications simultaneously, reducing development time by 30-40% compared to native dual-platform development (Google Developer Report, 2022).
- **UI Consistency:** Flutter's widget-based rendering engine draws directly to the device canvas using the Skia/Impeller graphics engine, guaranteeing pixel-perfect UI consistency across all device models and operating system versions.
- **Performance:** Flutter applications compile to native ARM machine code (not interpreted JavaScript), achieving 60fps rendering and native-equivalent performance for data-intensive clinical dashboards.
- **Growing Ecosystem:** The pub.dev package repository provides over 35,000 Flutter packages, including mature integrations with Supabase, SQLite, PDF generation, barcode scanning, and biometric authentication — all relevant to healthcare applications.

Notable healthcare applications built on Flutter include Google Health (Fitbit integration), Nyaho Medical Centre mobile app (Ghana), and several WHO pilot digital health tools deployed across Africa. The Flutter framework is explicitly recommended by the WHO Digital Health Centre of Excellence (DHCE) as a suitable framework for mHealth development in resource-constrained settings.

---

## 2.7 SUPABASE AS A BACKEND-AS-A-SERVICE FOR HEALTHCARE

Supabase is an open-source Backend-as-a-Service platform built on top of PostgreSQL — one of the world's most battle-tested, ACID-compliant relational database engines. Supabase provides:

- **Instant RESTful API:** Automatic REST API generation from PostgreSQL table schemas, enabling Flutter clients to perform CRUD operations without writing custom backend code.
- **Real-Time Subscriptions:** WebSocket-based real-time data change notifications, enabling live updates to appointment boards and billing dashboards without manual polling.
- **Built-In Authentication:** Supabase Auth provides email/password, OAuth, and magic link authentication flows with JWT session management.
- **Row Level Security (RLS):** Native PostgreSQL RLS policy enforcement, allowing per-row data access restrictions without application-layer middleware.
- **Open Source & Self-Hostable:** The entire Supabase stack (PostgreSQL, PostgREST, GoTrue, Realtime) is open-source and can be deployed on any cloud provider, supporting data sovereignty requirements.

For healthcare applications, Supabase's PostgreSQL foundation provides ACID transaction guarantees, foreign key referential integrity, and JSONB column support — all critical for maintaining consistent clinical data across concurrent multi-user operations. The ability to define RLS policies directly in SQL enables fine-grained data access control without requiring a custom authorization middleware layer.

---

## 2.8 REVIEW OF RELATED COMMERCIAL SYSTEMS

The following table summarizes key features of existing hospital management systems relevant to Mancare:

| System | Platform | Mobile Support | Cloud Backend | Role-Based Access | Open Source | Cost |
|--------|----------|---------------|---------------|-------------------|-------------|------|
| **Epic Systems** | Web/Desktop | Limited mobile app | AWS Cloud | Full RBAC | No | $50K–$500K+ |
| **Cerner PowerChart** | Web/Desktop | iOS/Android app | Azure Cloud | Full RBAC | No | $30K–$200K+ |
| **OpenMRS** | Web | Limited | Self-hosted | Basic roles | Yes | Free |
| **Meditech Expanse** | Web/Desktop | Mobile browser | Cloud | Full RBAC | No | $20K–$150K+ |
| **KenyaEMR** | Web | No native app | Self-hosted | Partial RBAC | Yes | Free |
| **AfyaEHR** | Web | Limited | Cloud | Basic | Partial | Freemium |
| **Mancare (This Project)** | Flutter Mobile/Web | Full native app | Supabase Cloud | Full 3-tier RBAC | Open-source stack | Free |

**Key Research Gaps Identified from the Comparative Review:**

1. Enterprise systems (Epic, Cerner, Meditech) offer comprehensive functionality but are economically inaccessible to small healthcare providers in developing economies.
2. Open-source alternatives (OpenMRS, KenyaEMR) lack native mobile applications and require significant technical expertise to deploy and maintain.
3. No existing free/open-source system provides a fully native Flutter mobile application with role-aware dashboards for all three primary clinical roles (Administrator, Doctor, Patient) and an integrated billing module.
4. None of the reviewed systems implement a dual-mode database architecture (cloud + offline local fallback) for network-resilient mobile deployment.

---

## 2.9 RESEARCH GAPS AND JUSTIFICATION

Based on the literature review, the following specific research gaps justify the development of Mancare:

1. **Mobile-First Design Gap:** Most HMS solutions treat mobile as a secondary access channel (mobile browser or stripped-down companion app) rather than a primary application platform. Mancare addresses this gap by building a fully native Flutter mobile application as the primary interface for all user roles.

2. **Affordability Gap:** The absence of fully-featured, open-stack HMS solutions accessible to small and medium healthcare providers in developing economies creates a significant underserved market. Mancare uses entirely free, open-source technology (Flutter + Supabase) with zero licensing costs.

3. **Offline Resilience Gap:** Existing cloud-based HMS solutions typically require continuous internet connectivity. Mancare's dual-database architecture (Supabase cloud + SharedPreferences local fallback) provides operational continuity in environments with unreliable internet infrastructure.

4. **Integrated Billing Gap:** Many open-source HMS solutions separate billing management into external systems. Mancare integrates billing directly into the clinical workflow — linking billing records to specific appointments and treatments for complete financial traceability.

---

## 2.10 CHAPTER SUMMARY

This chapter provided a comprehensive review of existing literature and commercial systems relevant to the Mancare project. Key findings established that:
- Modern EHR systems demonstrably improve patient safety and clinical efficiency, yet remain economically inaccessible to most healthcare providers in developing economies.
- Role-based access control is a regulatory requirement and clinical best practice for healthcare information systems.
- Cloud computing and mobile health applications are transforming healthcare delivery globally.
- Flutter and Supabase represent a uniquely powerful, cost-effective open-source development stack for mobile healthcare management systems.
- Significant gaps exist in the market for affordable, mobile-first, role-aware HMS solutions with offline resilience capabilities.

These gaps directly justify the design, scope, and technical architecture choices implemented in the Mancare project, which is detailed in the following chapters.
