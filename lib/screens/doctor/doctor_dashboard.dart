import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';
import '../../core/theme/app_theme.dart';
import '../hospital/patients_screen.dart';
import 'patient_medical_records_screen.dart';

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({super.key});

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> {
  int _currentIndex = 0;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openRegisterPatient() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const PatientFormSheet(),
    );
  }

  void _openScheduleAppointment() {
    final db = context.read<DatabaseProvider>();
    if (db.patients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Ensure at least 1 Patient is registered before scheduling a consultation!"),
          backgroundColor: AppTheme.warning,
        ),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const DoctorAppointmentBookingSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final db = context.watch<DatabaseProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final doctorId = auth.currentDoctor?.id ?? '';
    final doctorName = auth.currentDoctor?.name ?? 'Doctor';

    // Doctor specific filtered datasets
    final myAppts = db.appointments.where((a) => a.doctorId == doctorId || doctorId.isEmpty).toList();
    final myPatients = db.patients; // Can see all hospital patients or filter createdById if desired
    final myTreatments = db.treatments.where((t) => t.doctorId == doctorId || doctorId.isEmpty).toList();
    final myPrescriptions = db.prescriptions.where((p) => p.doctorId == doctorId || doctorId.isEmpty).toList();
    final myBilling = db.billings.where((b) => b.doctorId == doctorId || doctorId.isEmpty).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
              child: const Icon(Icons.medical_services, color: AppTheme.primary, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doctorName,
                  style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  auth.currentDoctor?.specialization ?? "Doctor Portal",
                  style: TextStyle(fontSize: 11, color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: "Refresh Data",
            icon: const Icon(Icons.refresh),
            onPressed: () => db.refreshAllData(auth.hospitalId),
          ),
          IconButton(
            tooltip: "Logout Portal",
            icon: const Icon(Icons.logout),
            onPressed: () => auth.logout(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => db.refreshAllData(auth.hospitalId),
        child: _buildCurrentTabContent(context, myAppts, myPatients, myTreatments, myPrescriptions, myBilling),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() {
          _currentIndex = idx;
          _searchQuery = '';
          _searchController.clear();
        }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month, color: AppTheme.primary),
            label: 'Consultations',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people, color: AppTheme.primary),
            label: 'Patients',
          ),
          NavigationDestination(
            icon: Icon(Icons.medical_information_outlined),
            selectedIcon: Icon(Icons.medical_information, color: AppTheme.primary),
            label: 'Records & Rx',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: AppTheme.primary),
            label: 'Billing',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _openScheduleAppointment,
              icon: const Icon(Icons.add_task),
              label: const Text("Add Consultation"),
            )
          : _currentIndex == 1
              ? FloatingActionButton.extended(
                  onPressed: _openRegisterPatient,
                  icon: const Icon(Icons.person_add),
                  label: const Text("Add Patient"),
                )
              : null,
    );
  }

  Widget _buildCurrentTabContent(
    BuildContext context,
    List<Appointment> myAppts,
    List<Patient> myPatients,
    List<Treatment> myTreatments,
    List<Prescription> myPrescriptions,
    List<Billing> myBilling,
  ) {
    switch (_currentIndex) {
      case 0:
        return _buildConsultationsTab(myAppts);
      case 1:
        return _buildPatientsTab(myPatients);
      case 2:
        return _buildRecordsTab(myTreatments, myPrescriptions);
      case 3:
        return _buildBillingTab(myBilling);
      default:
        return _buildConsultationsTab(myAppts);
    }
  }

  // ─────── TAB 0: CONSULTATIONS & APPOINTMENTS ───────
  Widget _buildConsultationsTab(List<Appointment> myAppts) {
    final pending = myAppts.where((a) => a.status == AppointmentStatus.pending).length;
    final approved = myAppts.where((a) => a.status == AppointmentStatus.approved).length;
    final completed = myAppts.where((a) => a.status == AppointmentStatus.completed).length;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Stats Row
          Row(
            children: [
              Expanded(
                child: _statCard("Pending", pending.toString(), Icons.hourglass_empty, AppTheme.warning),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard("Scheduled", approved.toString(), Icons.event_available, AppTheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard("Completed", completed.toString(), Icons.check_circle, AppTheme.success),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            "My Consultations & Schedule",
            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (myAppts.isEmpty)
            _buildEmptyState("No appointments scheduled", Icons.calendar_today_outlined, "Click 'Add Consultation' to schedule a patient.")
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: myAppts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                final apt = myAppts[idx];
                return _buildConsultationCard(apt);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildConsultationCard(Appointment apt) {
    final dateStr = DateFormat("dd MMM yyyy").format(apt.appointmentDate);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color statusColor = AppTheme.warning;
    if (apt.status == AppointmentStatus.approved) statusColor = AppTheme.primary;
    if (apt.status == AppointmentStatus.completed) statusColor = AppTheme.success;
    if (apt.status == AppointmentStatus.cancelled) statusColor = AppTheme.error;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        apt.patientName ?? "Patient Consultation",
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Symptoms/Complaint: ${apt.notes.isEmpty ? 'General assessment' : apt.notes}",
                        style: TextStyle(fontSize: 12, color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    apt.status.name.toUpperCase(),
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 10),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 14, color: AppTheme.primary),
                    const SizedBox(width: 6),
                    Text(dateStr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time, size: 14, color: AppTheme.primary),
                    const SizedBox(width: 6),
                    Text(apt.timeSlot, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                  ],
                ),
                Row(
                  children: [
                    if (apt.status == AppointmentStatus.pending) ...[
                      IconButton(
                        icon: const Icon(Icons.close, color: AppTheme.error, size: 20),
                        tooltip: "Cancel Consultation",
                        onPressed: () => _updateStatus(apt.id, AppointmentStatus.cancelled),
                      ),
                      IconButton(
                        icon: const Icon(Icons.check, color: AppTheme.success, size: 20),
                        tooltip: "Approve Consultation",
                        onPressed: () => _updateStatus(apt.id, AppointmentStatus.approved),
                      ),
                    ],
                    if (apt.status == AppointmentStatus.approved)
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => PatientMedicalRecordsScreen(appointment: apt)),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                        icon: const Icon(Icons.edit_note, size: 16),
                        label: const Text("Examine & Prescribe"),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _updateStatus(String id, AppointmentStatus status) async {
    final db = context.read<DatabaseProvider>();
    final auth = context.read<AuthProvider>();
    await db.updateAppointmentStatus(id, status, auth.hospitalId ?? '', doctorId: auth.currentDoctor?.id);
  }

  // ─────── TAB 1: PATIENTS REGISTRY ───────
  Widget _buildPatientsTab(List<Patient> myPatients) {
    final auth = context.watch<AuthProvider>();
    final doctorId = auth.currentDoctor?.id;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filtered = myPatients.where((p) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return p.name.toLowerCase().contains(q) || p.phone.contains(q) || (p.bloodGroup?.toLowerCase().contains(q) ?? false);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: "Search patient by name, phone...",
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? _buildEmptyState("No matching patients", Icons.person_off_outlined, "Click 'Add Patient' to register a new patient.")
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  itemCount: filtered.length,
                  itemBuilder: (context, idx) {
                    final p = filtered[idx];
                    final isCreatedByMe = p.createdById == doctorId;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: AppTheme.success.withValues(alpha: 0.15),
                              child: const Icon(Icons.person, color: AppTheme.success, size: 26),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        p.name,
                                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                      if (p.bloodGroup != null && p.bloodGroup!.isNotEmpty) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppTheme.error.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            p.bloodGroup!,
                                            style: const TextStyle(color: AppTheme.error, fontSize: 10, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Phone: ${p.phone} • DOB: ${DateFormat('yyyy-MM-dd').format(p.dateOfBirth)}",
                                    style: TextStyle(color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary, fontSize: 13),
                                  ),
                                  const SizedBox(height: 6),
                                  if (p.createdByName != null && p.createdByName!.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: isCreatedByMe ? AppTheme.success.withValues(alpha: 0.12) : AppTheme.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(isCreatedByMe ? Icons.check_circle : Icons.attribution_outlined, size: 12, color: isCreatedByMe ? AppTheme.success : AppTheme.primary),
                                          const SizedBox(width: 4),
                                          Text(
                                            isCreatedByMe ? "Created by You" : "Added by: ${p.createdByName}",
                                            style: TextStyle(fontSize: 11, color: isCreatedByMe ? AppTheme.success : AppTheme.primary, fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ─────── TAB 2: MEDICAL RECORDS & PRESCRIPTIONS ───────
  Widget _buildRecordsTab(List<Treatment> myTreatments, List<Prescription> myPrescriptions) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text("Treatments & Diagnoses (${myTreatments.length})", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (myTreatments.isEmpty)
            _buildEmptyState("No treatment logs yet", Icons.medical_information_outlined, "Examine an approved appointment to add records.")
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: myTreatments.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final t = myTreatments[idx];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(t.diagnosis, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text(DateFormat("dd MMM yyyy").format(t.createdAt), style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text("Plan: ${t.treatmentPlan}", style: TextStyle(fontSize: 13, color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary)),
                        if (t.notes.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text("Notes: ${t.notes}", style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          const SizedBox(height: 28),
          Text("Issued Prescriptions (${myPrescriptions.length})", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (myPrescriptions.isEmpty)
            _buildEmptyState("No prescriptions issued", Icons.medication_outlined, "Medications prescribed during checkups will show here.")
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: myPrescriptions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final rx = myPrescriptions[idx];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                      child: const Icon(Icons.medication, color: AppTheme.primary, size: 22),
                    ),
                    title: Text("${rx.medicationName} (${rx.dosage})", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                    subtitle: Text("Take ${rx.frequency} for ${rx.duration} • ${rx.instructions}\nPatient: ${rx.patientName}"),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // ─────── TAB 3: BILLING & INVOICES ───────
  Widget _buildBillingTab(List<Billing> myBilling) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text("Consultation & Treatment Invoices", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (myBilling.isEmpty)
            _buildEmptyState("No billing invoices found", Icons.receipt_long_outlined, "Invoices auto-generate when you create/complete consultations.")
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: myBilling.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                final b = myBilling[idx];
                final isPaid = b.paymentStatus.toLowerCase() == 'paid';
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(b.patientName ?? "Patient Invoice", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (isPaid ? AppTheme.success : AppTheme.warning).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                b.paymentStatus.toUpperCase(),
                                style: TextStyle(color: isPaid ? AppTheme.success : AppTheme.warning, fontWeight: FontWeight.bold, fontSize: 10),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text("Invoice ID: #${b.id} • Date: ${DateFormat("dd/MM/yyyy").format(b.createdAt)}", style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Total Amount Due:", style: GoogleFonts.outfit(fontSize: 14)),
                            Text("₦${b.netAmount.toStringAsFixed(2)}", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String count, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          Text(count, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 22)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, IconData icon, String subtitle) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(36.0),
        child: Column(
          children: [
            Icon(icon, size: 64, color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
            const SizedBox(height: 14),
            Text(title, style: GoogleFonts.outfit(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}

// ─────── DOCTOR APPOINTMENT BOOKING SHEET ───────
class DoctorAppointmentBookingSheet extends StatefulWidget {
  const DoctorAppointmentBookingSheet({super.key});

  @override
  State<DoctorAppointmentBookingSheet> createState() => _DoctorAppointmentBookingSheetState();
}

class _DoctorAppointmentBookingSheetState extends State<DoctorAppointmentBookingSheet> {
  final _formKey = GlobalKey<FormState>();
  final _dateCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String? _selectedPatientId;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _timeSlot = "09:00 - 09:30 AM";

  final _timeSlots = [
    "09:00 - 09:30 AM",
    "09:30 - 10:00 AM",
    "10:00 - 10:30 AM",
    "10:30 - 11:00 AM",
    "11:00 - 11:30 AM",
    "11:30 - 12:00 PM",
    "02:00 - 02:30 PM",
    "02:30 - 03:00 PM",
    "03:00 - 03:30 PM",
    "03:30 - 04:00 PM",
  ];

  @override
  void initState() {
    super.initState();
    final db = context.read<DatabaseProvider>();
    if (db.patients.isNotEmpty) _selectedPatientId = db.patients.first.id;
    _dateCtrl.text = DateFormat('yyyy-MM-dd').format(_selectedDate);
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
        _dateCtrl.text = DateFormat('yyyy-MM-dd').format(date);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedPatientId == null) return;

    final auth = context.read<AuthProvider>();
    final db = context.read<DatabaseProvider>();
    final doctorId = auth.currentDoctor?.id ?? '';

    final apt = Appointment(
      id: 'apt-${DateTime.now().millisecondsSinceEpoch}',
      hospitalId: auth.hospitalId,
      patientId: _selectedPatientId!,
      doctorId: doctorId,
      appointmentDate: _selectedDate,
      timeSlot: _timeSlot,
      status: AppointmentStatus.pending,
      notes: _notesCtrl.text.trim(),
    );

    final ok = await db.createAppointment(apt);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Consultation booked and attributed to your schedule!"),
          backgroundColor: AppTheme.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 24,
        left: 24,
        right: 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Schedule New Consultation", style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const Divider(),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedPatientId,
                decoration: const InputDecoration(labelText: "Select Patient", prefixIcon: Icon(Icons.person)),
                dropdownColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                items: db.patients.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                onChanged: (v) => setState(() => _selectedPatientId = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _dateCtrl,
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: const InputDecoration(labelText: "Date", prefixIcon: Icon(Icons.calendar_today)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _timeSlot,
                      decoration: const InputDecoration(labelText: "Time Slot", prefixIcon: Icon(Icons.access_time)),
                      dropdownColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                      items: _timeSlots.map((slot) => DropdownMenuItem(value: slot, child: Text(slot))).toList(),
                      onChanged: (v) => setState(() => _timeSlot = v ?? _timeSlots.first),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: "Symptoms / Clinical Notes", prefixIcon: Icon(Icons.notes)),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submit,
                child: const Text("Confirm & Schedule Consultation"),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
