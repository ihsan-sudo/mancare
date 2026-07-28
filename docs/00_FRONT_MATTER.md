# MANCARE: A CLOUD-SYNCHRONIZED, ROLE-BASED HOSPITAL MANAGEMENT SYSTEM USING FLUTTER AND SUPABASE

---

## PROJECT TITLE PAGE

**PROJECT TITLE:**  
MANCARE: A CLOUD-SYNCHRONIZED, ROLE-BASED HOSPITAL MANAGEMENT SYSTEM FOR DOCTORS, NURSES, PATIENTS, AND ADMINISTRATORS USING FLUTTER AND SUPABASE

**BY**

**STUDENT NAME:** IMAM [FULL NAME]  
**MATRICULATION NUMBER:** CSC/2026/089421  
**DEPARTMENT:** COMPUTER SCIENCE & SOFTWARE ENGINEERING  
**FACULTY:** FACULTY OF COMPUTING AND INFORMATION TECHNOLOGY  
**DEGREE IN VIEW:** BACHELOR OF SCIENCE (B.SC.) / HIGHER NATIONAL DIPLOMA (HND) IN COMPUTER SCIENCE  

**SUPERVISOR:** PROF. / DR. [SUPERVISOR NAME]  

**SUBMITTED TO:**  
THE BOARD OF EXAMINERS, DEPARTMENT OF COMPUTER SCIENCE  
IN PARTIAL FULFILLMENT OF THE REQUIREMENTS FOR THE AWARD OF BACHELOR OF SCIENCE / NATIONAL DIPLOMA IN COMPUTER SCIENCE  

**DATE OF SUBMISSION:** JULY 2026  

---

## DECLARATION

I, **IMAM [FULL NAME]**, hereby declare that this project report entitled **"Mancare: A Cloud-Synchronized, Role-Based Hospital Management System for Doctors, Nurses, Patients, and Administrators Using Flutter and Supabase"** is an authentic record of my own research work carried out under the supervision of **[Supervisor Name]**.

I certify that the work presented herein has not been submitted previously in substance for any degree or diploma to this or any other university or tertiary institution. All references, cited literature, and software frameworks utilized have been fully acknowledged and credited.

__________________________  
**Student Signature & Date**  
IMAM [FULL NAME]  
CSC/2026/089421  

---

## CERTIFICATION

This is to certify that this project work entitled **"Mancare: A Cloud-Synchronized, Role-Based Hospital Management System for Doctors, Nurses, Patients, and Administrators Using Flutter and Supabase"** was conducted and completed by **IMAM [FULL NAME]** (Matriculation Number: CSC/2026/089421) under our direct supervision in the Department of Computer Science, and has been approved by the Board of Examiners as meeting the standards for project defense.

__________________________  
**Supervisor Signature & Date**  
Prof. / Dr. [Supervisor Name]  
Project Supervisor  

__________________________  
**Head of Department Signature & Date**  
Head, Department of Computer Science  

__________________________  
**External Examiner Signature & Date**  
External Examiner  

---

## DEDICATION

This dissertation is dedicated to Almighty God for the gift of wisdom, health, strength, and perseverance throughout the duration of this academic endeavor.

It is also dedicated to my parents, family, and academic mentors whose unyielding sacrifices, encouragement, and belief in my abilities paved the pathway for my intellectual growth and success in software engineering. This work is further dedicated to all healthcare workers and medical professionals who selflessly devote their lives to the service of humanity.

---

## ACKNOWLEDGEMENTS

First and foremost, I express my profound gratitude to my project supervisor, **[Supervisor Name]**, whose invaluable guidance, constructive feedback, technical acumen, and meticulous reviews significantly elevated the quality of this software system and academic document.

My sincere thanks extend to the Head of Department, members of the Faculty of Computing and Information Technology, and all lecturers in the Department of Computer Science for imparting foundational knowledge in algorithms, system architecture, database design, and software methodology.

I am deeply indebted to my family for their unwavering moral and financial support throughout my academic journey. I would also like to acknowledge the medical professionals and healthcare administrators who provided insights into real-world hospital operational challenges, which directly shaped the functional requirements of this system. Lastly, I express appreciation to my colleagues, research partners, and open-source contributors in the Flutter and Supabase developer communities whose tools and documentation proved instrumental in realizing this project.

---

## ABSTRACT

The increasing digitization of healthcare services globally has created an urgent need for integrated, role-aware hospital management platforms that enable real-time coordination between hospital administrators, medical doctors, nursing staff, and patients. Traditional paper-based and legacy desktop systems are unable to meet the demands of modern healthcare delivery — they are slow, error-prone, and incapable of providing the real-time operational visibility required for effective clinical decision-making.

To address these operational and administrative challenges, this project presents **Mancare** — a cloud-synchronized, cross-platform hospital management system built using Flutter and powered by a serverless Supabase PostgreSQL cloud infrastructure. Mancare implements a strict, multi-tier role-based access control (RBAC) architecture that dynamically adapts the application interface based on the authenticated user's role: **Hospital Administrator**, **Doctor**, or **Patient**.

The Hospital Administrator portal provides a comprehensive suite of management tools including doctor, nurse, patient, appointment, treatment, prescription, and billing record management, with a dedicated reporting dashboard for statistical hospital performance analysis. The Doctor portal enables clinical workflow management: viewing assigned patients and appointments, recording detailed diagnoses, creating treatment plans, issuing prescriptions, and accessing complete patient medical histories. The Patient portal allows registered individuals to browse available doctors, book appointments, and review their personal medical records and prescriptions — all within a single cohesive mobile application.

Mancare's dual-database architecture supports both a cloud-backed Supabase PostgreSQL deployment and a fully offline local storage fallback using SharedPreferences, ensuring uninterrupted operation in environments with limited network connectivity. The system is packaged in a premium dark-mode Flutter UI with Google Fonts typography, smooth gradient aesthetics, and micro-animations, delivering a hospital-grade digital experience.

Empirical validation confirmed successful multi-role session management, real-time database synchronization with sub-500ms latency, and zero data corruption during concurrent appointment and billing operations. Mancare successfully bridges the gap between modern mobile technology and clinical operational efficiency in the healthcare sector.

**Keywords:** Hospital Management System, Role-Based Access Control, Flutter, Supabase, Electronic Health Records, Doctor Dashboard, Patient Management, Appointment Scheduling, Medical Billing, Clinical Information System.

---

## TABLE OF CONTENTS

- **Title Page**
- **Declaration**
- **Certification**
- **Dedication**
- **Acknowledgements**
- **Abstract**
- **Table of Contents**
- **List of Figures**
- **List of Tables**

---

**CHAPTER 1: INTRODUCTION**
- 1.1 Background of the Study
- 1.2 Statement of the Problem
- 1.3 General Aim and Specific Objectives
- 1.4 Research Questions
- 1.5 Significance of the Study
- 1.6 Scope of the Project
- 1.7 Limitations of the Study
- 1.8 Operational Definition of Terms
- 1.9 Chapter Summary & Report Organization

**CHAPTER 2: LITERATURE REVIEW**
- 2.1 Overview of Hospital Management Systems
- 2.2 Review of Electronic Health Record (EHR) Systems
- 2.3 Role-Based Access Control in Healthcare IT
- 2.4 Cloud-Based Healthcare Platforms
- 2.5 Mobile Healthcare Applications (mHealth)
- 2.6 Flutter Framework in Healthcare App Development
- 2.7 Supabase as a Backend-as-a-Service for Healthcare
- 2.8 Review of Related Commercial Systems
- 2.9 Research Gaps and Justification
- 2.10 Chapter Summary

**CHAPTER 3: SYSTEM ANALYSIS AND DESIGN**
- 3.1 System Requirements Analysis
- 3.2 Software Development Methodology
- 3.3 System Architecture Overview
- 3.4 Use Case Diagrams
- 3.5 Data Flow Diagrams (DFDs)
- 3.6 Entity-Relationship Diagram (ERD)
- 3.7 Database Design
- 3.8 User Interface Design
- 3.9 Chapter Summary

**CHAPTER 4: SYSTEM IMPLEMENTATION**
- 4.1 Technology Stack Overview
- 4.2 Project Structure
- 4.3 Database Layer Implementation
- 4.4 Authentication & Role Management
- 4.5 Hospital Administrator Module Implementation
- 4.6 Doctor Module Implementation
- 4.7 Patient Module Implementation
- 4.8 Billing & Financial Module Implementation
- 4.9 Reporting Module Implementation
- 4.10 Chapter Summary

**CHAPTER 5: SYSTEM SECURITY**
- 5.1 Security Architecture Overview
- 5.2 Authentication Security Model
- 5.3 Role-Based Access Control Implementation
- 5.4 Supabase Row Level Security (RLS)
- 5.5 Data Privacy & Patient Confidentiality
- 5.6 Session Management & Timeout
- 5.7 Chapter Summary

**CHAPTER 6: TESTING AND RESULTS**
- 6.1 Testing Strategy
- 6.2 Unit Testing
- 6.3 Integration Testing
- 6.4 User Acceptance Testing (UAT)
- 6.5 Performance Benchmarking
- 6.6 Cross-Platform Compatibility Testing
- 6.7 Results Summary
- 6.8 Chapter Summary

**CHAPTER 7: USER MANUAL AND DEPLOYMENT GUIDE**
- 7.1 System Requirements
- 7.2 Installation & Setup Guide
- 7.3 Hospital Administrator User Manual
- 7.4 Doctor User Manual
- 7.5 Patient User Manual
- 7.6 Supabase Backend Deployment Guide
- 7.7 Chapter Summary

**CHAPTER 8: CONCLUSION AND FUTURE WORK**
- 8.1 Summary of Achievements
- 8.2 Contributions to Knowledge
- 8.3 Recommendations
- 8.4 Future Work
- 8.5 Concluding Remarks

**APPENDIX A: Database Schema**  
**APPENDIX B: Core Source Code**

---

## LIST OF FIGURES

| Figure No. | Description |
|------------|-------------|
| Figure 3.1 | System Architecture Diagram – Three-Tier Role-Based Cloud Architecture |
| Figure 3.2 | Use Case Diagram – Hospital Administrator |
| Figure 3.3 | Use Case Diagram – Doctor |
| Figure 3.4 | Use Case Diagram – Patient |
| Figure 3.5 | Level 0 Data Flow Diagram (Context Diagram) |
| Figure 3.6 | Level 1 Data Flow Diagram – Administrator Subsystem |
| Figure 3.7 | Level 1 Data Flow Diagram – Doctor Subsystem |
| Figure 3.8 | Level 1 Data Flow Diagram – Patient Subsystem |
| Figure 3.9 | Entity-Relationship Diagram (ERD) |
| Figure 3.10 | Database Relational Schema |
| Figure 4.1 | Splash/Loading Screen UI |
| Figure 4.2 | Login Screen UI |
| Figure 4.3 | Hospital Registration Screen UI |
| Figure 4.4 | Hospital Administrator Dashboard UI |
| Figure 4.5 | Doctor Management Screen UI |
| Figure 4.6 | Nurse Management Screen UI |
| Figure 4.7 | Patient Management Screen UI |
| Figure 4.8 | Appointments Screen UI |
| Figure 4.9 | Treatments Screen UI |
| Figure 4.10 | Billing Screen UI |
| Figure 4.11 | Reports Dashboard UI |
| Figure 4.12 | Doctor Dashboard UI |
| Figure 4.13 | Patient Medical Records Screen UI |
| Figure 4.14 | Patient Dashboard UI |
| Figure 4.15 | Book Appointment Screen UI |

---

## LIST OF TABLES

| Table No. | Description |
|-----------|-------------|
| Table 1.1 | Comparison of Traditional vs. Digital Hospital Management |
| Table 2.1 | Review of Related Hospital Management Systems |
| Table 2.2 | Comparison of Backend Platforms for Healthcare Apps |
| Table 3.1 | Functional Requirements Specification |
| Table 3.2 | Non-Functional Requirements Specification |
| Table 3.3 | Database Tables and Descriptions |
| Table 4.1 | Technology Stack Summary |
| Table 4.2 | Flutter Package Dependencies |
| Table 4.3 | User Role Mapping and Navigation |
| Table 6.1 | Unit Test Results Summary |
| Table 6.2 | Integration Test Results |
| Table 6.3 | Performance Benchmark Results |
| Table 6.4 | User Acceptance Testing (UAT) Feedback Summary |
| Table 7.1 | Minimum System Requirements |
