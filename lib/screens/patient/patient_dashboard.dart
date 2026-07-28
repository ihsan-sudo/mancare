import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';
import '../../core/theme/app_theme.dart';

import '../shared/billing_screen.dart';
import 'book_appointment_screen.dart';

class PatientDashboard extends StatefulWidget {
  const PatientDashboard({super.key});

  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}

class _PatientDashboardState extends State<PatientDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final dbProvider = Provider.of<DatabaseProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final patientId = auth.currentPatient?.id ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.health_and_safety, color: AppTheme.primary),
            SizedBox(width: 8),
            Text("Healthcare Hospital"),
          ],
        ),
        actions: [

          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => auth.logout(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primary,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textSecondary,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.calendar_month_outlined), text: "Appointments"),
            Tab(icon: Icon(Icons.assignment_outlined), text: "Medical Records"),
            Tab(icon: Icon(Icons.medication_outlined), text: "Prescriptions"),
            Tab(icon: Icon(Icons.account_balance_wallet_outlined), text: "Billing & Bills"),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => dbProvider.refreshAllData(auth.hospitalId),
        child: TabBarView(
          controller: _tabController,
          children: [
            _appointmentsTab(dbProvider, patientId),
            _medicalRecordsTab(dbProvider),
            _prescriptionsTab(dbProvider),
            _billingTab(dbProvider),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BookAppointmentScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text("Book Checkup"),
      ),
    );
  }

  // --- Appointments Tab ---
  Widget _appointmentsTab(DatabaseProvider db, String patientId) {
    final list = db.appointments;
    if (list.isEmpty) {
      return _emptyState(Icons.calendar_month, "No appointments scheduled");
    }
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: list.length,
      itemBuilder: (context, idx) {
        final apt = list[idx];
        final dateStr = DateFormat("EEEE, dd MMM yyyy").format(apt.appointmentDate);
        Color statusColor = AppTheme.warning;
        if (apt.status == AppointmentStatus.approved) statusColor = AppTheme.success;
        if (apt.status == AppointmentStatus.completed) statusColor = AppTheme.primary;
        if (apt.status == AppointmentStatus.cancelled) statusColor = AppTheme.error;

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      apt.doctorName ?? "Doctor",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: statusColor.withOpacity(0.2)),
                      ),
                      child: Text(
                        apt.status.name.toUpperCase(),
                        style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 9),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  "Dept: ${apt.departmentName ?? 'Clinic'}",
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 6),
                    Text(dateStr, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time, size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 6),
                    Text(apt.timeSlot, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  ],
                ),
                if (apt.notes.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    "Symptoms: ${apt.notes}",
                    style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                  ),
                ]
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Medical Records Tab ---
  Widget _medicalRecordsTab(DatabaseProvider db) {
    final list = db.treatments;
    if (list.isEmpty) {
      return _emptyState(Icons.assignment, "No medical records found");
    }
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: list.length,
      itemBuilder: (context, idx) {
        final t = list[idx];
        final dateStr = DateFormat("dd MMM yyyy").format(t.createdAt);
        final listPrescriptions = db.prescriptions.where((p) => p.treatmentId == t.id).toList();

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: Colors.purple.withOpacity(0.12),
              child: const Icon(Icons.history_edu_outlined, color: Colors.purple),
            ),
            title: Text(
              t.diagnosis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Text("Dr. ${t.doctorName ?? 'Staff'} • $dateStr"),
            childrenPadding: const EdgeInsets.all(20.0),
            expandedAlignment: Alignment.topLeft,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Treatment Plan & Recommendations",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    t.treatmentPlan,
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                  if (t.notes.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Text(
                      "Clinical Advice",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.notes,
                      style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
                    ),
                  ],
                  if (listPrescriptions.isNotEmpty) ...[
                    const Divider(height: 24),
                    const Text(
                      "Prescribed Medications",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.primary),
                    ),
                    const SizedBox(height: 8),
                    ...listPrescriptions.map((rx) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.medication_outlined, size: 16, color: AppTheme.primary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              "${rx.medicationName} (${rx.dosage}) - ${rx.frequency} for ${rx.duration}. Instruction: ${rx.instructions.isNotEmpty ? rx.instructions : 'None'}",
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    )),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Prescriptions Tab ---
  Widget _prescriptionsTab(DatabaseProvider db) {
    final list = db.prescriptions;
    if (list.isEmpty) {
      return _emptyState(Icons.medication, "No active prescriptions");
    }
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: list.length,
      itemBuilder: (context, idx) {
        final p = list[idx];
        final dateStr = DateFormat("dd MMM yyyy").format(p.createdAt);
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      p.medicationName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primary),
                    ),
                    Text(
                      dateStr,
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  "Dosage Size: ${p.dosage}",
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  "Take: ${p.frequency} for ${p.duration}",
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
                const Divider(height: 24),
                if (p.instructions.isNotEmpty) ...[
                  const Text(
                    "Usage Instructions",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    p.instructions,
                    style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  "Prescribed by: ${p.doctorName ?? 'Doctor Staff'}",
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Billing Tab ---
  Widget _billingTab(DatabaseProvider db) {
    final list = db.billings;
    final currency = NumberFormat.currency(symbol: "₦ ", decimalDigits: 2);
    if (list.isEmpty) {
      return _emptyState(Icons.account_balance_wallet, "No bills generated");
    }
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: list.length,
      itemBuilder: (context, idx) {
        final b = list[idx];
        final dateStr = DateFormat("dd MMM yyyy").format(b.createdAt);
        final isPaid = b.paymentStatus == 'paid';
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            title: Text(
              "Bill Reference: ${b.id.substring(0, 8).toUpperCase()}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              "Issued: $dateStr\nItems count: ${b.billingItems.length}",
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.4),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currency.format(b.netAmount),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: (isPaid ? AppTheme.success : AppTheme.error).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isPaid ? "PAID" : "UNPAID",
                    style: TextStyle(
                      color: isPaid ? AppTheme.success : AppTheme.error,
                      fontWeight: FontWeight.bold,
                      fontSize: 9,
                    ),
                  ),
                ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BillingScreen(billing: b)),
              );
            },
          ),
        );
      },
    );
  }

  Widget _emptyState(IconData icon, String text) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppTheme.textSecondary.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            text,
            style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
