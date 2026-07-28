import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';
import '../../core/theme/app_theme.dart';

import '../shared/billing_screen.dart';
import 'doctors_list_screen.dart';
import 'patients_list_screen.dart';
import 'reports_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final _deptNameController = TextEditingController();
  final _deptDescController = TextEditingController();

  @override
  void dispose() {
    _deptNameController.dispose();
    _deptDescController.dispose();
    super.dispose();
  }

  void _showAddDepartmentDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Create Department"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _deptNameController,
                decoration: const InputDecoration(labelText: "Department Name"),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _deptDescController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: "Description"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                _deptNameController.clear();
                _deptDescController.clear();
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = _deptNameController.text.trim();
                final desc = _deptDescController.text.trim();
                if (name.isNotEmpty) {
                  final db = Provider.of<DatabaseProvider>(context, listen: false);
                  final success = await db.createDepartment(name, desc);
                  if (success && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Department created successfully!"), backgroundColor: AppTheme.success),
                    );
                    _deptNameController.clear();
                    _deptDescController.clear();
                    Navigator.pop(context);
                  }
                }
              },
              child: const Text("Create"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final dbProvider = Provider.of<DatabaseProvider>(context);
    final formatCurrency = NumberFormat.currency(symbol: "₦ ", decimalDigits: 0);

    // Calculate Admin stats
    final totalDoctors = dbProvider.doctors.length;
    final totalPatients = dbProvider.patients.length;
    final totalAppointments = dbProvider.appointments.length;
    final totalRevenue = dbProvider.billings
        .where((b) => b.paymentStatus == 'paid')
        .fold<double>(0, (sum, b) => sum + b.netAmount);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.admin_panel_settings, color: AppTheme.primary),
            SizedBox(width: 8),
            Text("Admin Portal"),
          ],
        ),
        actions: [

          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authProvider.logout(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => dbProvider.refreshAllData(authProvider.hospitalId ?? ''),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Welcome Header
              Text(
                "Welcome,",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16),
              ),
              Text(
                authProvider.currentUser?.name ?? "Administrator",
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
              ),
              const SizedBox(height: 24),

              // Statistics grid (2x2)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.35,
                children: [
                  _statCard(
                    title: "Total Revenue",
                    value: formatCurrency.format(totalRevenue),
                    icon: Icons.monetization_on,
                    gradient: AppTheme.successGradient,
                  ),
                  _statCard(
                    title: "Appointments",
                    value: totalAppointments.toString(),
                    icon: Icons.calendar_month,
                    gradient: AppTheme.primaryGradient,
                  ),
                  _statCard(
                    title: "Active Doctors",
                    value: totalDoctors.toString(),
                    icon: Icons.medical_services,
                    gradient: AppTheme.accentGradient,
                  ),
                  _statCard(
                    title: "Patients Registry",
                    value: totalPatients.toString(),
                    icon: Icons.people,
                    gradient: AppTheme.darkGradient,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Quick Actions Row
              Text(
                "Quick Operations",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _actionButton(
                    label: "Add Dept",
                    icon: Icons.add_business,
                    onPressed: _showAddDepartmentDialog,
                  ),
                  _actionButton(
                    label: "Doctors",
                    icon: Icons.medical_services_outlined,
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const DoctorsListScreen()));
                    },
                  ),
                  _actionButton(
                    label: "Patients",
                    icon: Icons.people_outline,
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const PatientsListScreen()));
                    },
                  ),
                  _actionButton(
                    label: "Reports",
                    icon: Icons.bar_chart_outlined,
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen()));
                    },
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Recent Appointments Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Recent Appointments",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text("View All"),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Appointments list
              dbProvider.appointments.isEmpty
                  ? Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          children: [
                            Icon(Icons.calendar_today, size: 40, color: AppTheme.textSecondary.withOpacity(0.5)),
                            const SizedBox(height: 12),
                            const Text("No appointments scheduled yet"),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: dbProvider.appointments.length > 5 ? 5 : dbProvider.appointments.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, idx) {
                        final apt = dbProvider.appointments[idx];
                        return _appointmentCard(apt, authProvider.hospitalId ?? '');
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required Gradient gradient,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: gradient,
        boxShadow: [
          BoxShadow(
            color: gradient.colors.first.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: Colors.white, size: 24),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.75),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        IconButton.filledTonal(
          onPressed: onPressed,
          icon: Icon(icon, size: 24),
          style: IconButton.styleFrom(
            padding: const EdgeInsets.all(16),
            backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
            foregroundColor: AppTheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark ? AppTheme.textPrimary : AppTheme.lightTextPrimary,
          ),
        ),
      ],
    );
  }

  Widget _appointmentCard(Appointment apt, String hospitalId) {
    final dateStr = DateFormat("dd MMM yyyy").format(apt.appointmentDate);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    Color statusColor = AppTheme.warning;
    if (apt.status == AppointmentStatus.approved) statusColor = AppTheme.success;
    if (apt.status == AppointmentStatus.completed) statusColor = AppTheme.primary;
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      apt.patientName ?? "Patient",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Doctor: ${apt.doctorName ?? 'Staff'} (${apt.departmentName ?? 'Clinic'})",
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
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
                    const Icon(Icons.calendar_today, size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 6),
                    Text(dateStr, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time, size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 6),
                    Text(apt.timeSlot, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  ],
                ),
                // Actions for Pending appointments
                if (apt.status == AppointmentStatus.pending)
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: AppTheme.error, size: 18),
                        onPressed: () {
                          Provider.of<DatabaseProvider>(context, listen: false)
                              .updateAppointmentStatus(apt.id, AppointmentStatus.cancelled, hospitalId);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.check, color: AppTheme.success, size: 18),
                        onPressed: () {
                          Provider.of<DatabaseProvider>(context, listen: false)
                              .updateAppointmentStatus(apt.id, AppointmentStatus.approved, hospitalId);
                        },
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
}
