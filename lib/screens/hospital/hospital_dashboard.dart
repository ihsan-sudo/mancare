import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import 'doctors_screen.dart';
import 'nurses_screen.dart';
import 'patients_screen.dart';
import 'appointments_screen.dart';
import 'treatments_screen.dart';
import 'billing_screen.dart';


class HospitalDashboard extends StatefulWidget {
  const HospitalDashboard({super.key});

  @override
  State<HospitalDashboard> createState() => _HospitalDashboardState();
}

class _HospitalDashboardState extends State<HospitalDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.isLoggedIn) {
        context.read<DatabaseProvider>().refreshAllData(auth.hospitalId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final db = context.watch<DatabaseProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!auth.isLoggedIn) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final hospital = auth.hospital!;
    final totalRevenue = db.billings
        .where((b) => b.paymentStatus.toLowerCase() == 'paid')
        .fold<double>(0.0, (sum, item) => sum + item.netAmount);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              hospital.name,
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            Text(
              "Admin Portal • ${hospital.type} Hospital",
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
              ),
            ),
          ],
        ),
        actions: [

          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppTheme.error),
            onPressed: () async {
              await auth.logout();
              if (mounted) {
                Navigator.of(context).pushReplacementNamed('/login');
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => db.refreshAllData(auth.hospitalId),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Banner
              _buildWelcomeBanner(hospital, isDark),
              const SizedBox(height: 24),

              // Statistics Grid
              Text(
                "Hospital Stats",
                style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildStatsGrid(db, totalRevenue),
              const SizedBox(height: 28),

              // Management Core Modules
              Text(
                "Hospital Registry & Modules",
                style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildModulesGrid(context),
              const SizedBox(height: 28),

              // Recent Appointments List
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Upcoming Appointments",
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AppointmentsScreen()),
                    ),
                    child: const Text("View All"),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildRecentAppointments(db, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner(Hospital hospital, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Hello, ${hospital.adminName}!",
            style: GoogleFonts.outfit(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Manage doctors, nurses, patients and billing configurations seamlessly.",
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              "License: ${hospital.licenseNumber}",
              style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(DatabaseProvider db, double revenue) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard("Doctors", "${db.doctors.length}", Icons.medical_services_rounded, AppTheme.primary),
        _buildStatCard("Nurses", "${db.nurses.length}", Icons.health_and_safety_rounded, AppTheme.secondary),
        _buildStatCard("Patients", "${db.patients.length}", Icons.people_alt_rounded, AppTheme.success),
        _buildStatCard("Total Paid", "₦${revenue.toStringAsFixed(0)}", Icons.monetization_on_rounded, AppTheme.warning),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModulesGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 0.95,
      children: [
        _buildModuleItem(context, "Doctors", Icons.medical_services, AppTheme.primary, const DoctorsScreen()),
        _buildModuleItem(context, "Nurses", Icons.health_and_safety, AppTheme.secondary, const NursesScreen()),
        _buildModuleItem(context, "Patients", Icons.people, AppTheme.success, const PatientsScreen()),
        _buildModuleItem(context, "Appts", Icons.calendar_month, AppTheme.warning, const AppointmentsScreen()),
        _buildModuleItem(context, "Records", Icons.receipt_long, Colors.purple, const TreatmentsScreen()),
        _buildModuleItem(context, "Billing", Icons.account_balance_wallet, AppTheme.error, const BillingScreen()),
      ],
    );
  }

  Widget _buildModuleItem(BuildContext context, String title, IconData icon, Color color, Widget screen) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentAppointments(DatabaseProvider db, bool isDark) {
    final list = db.appointments.take(5).toList();

    if (list.isEmpty) {
      return Card(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(Icons.calendar_today_outlined, size: 40, color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
              const SizedBox(height: 12),
              const Text("No upcoming appointments found.", style: TextStyle(fontSize: 13)),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (context, idx) {
        final apt = list[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
              child: const Icon(Icons.person, color: AppTheme.primary, size: 20),
            ),
            title: Text(apt.patientName ?? "Patient"),
            subtitle: Text("With ${apt.doctorName} • ${apt.timeSlot}"),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(apt.status).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                apt.status.name.toUpperCase(),
                style: TextStyle(
                  color: _getStatusColor(apt.status),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getStatusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return AppTheme.warning;
      case AppointmentStatus.approved:
        return AppTheme.primary;
      case AppointmentStatus.completed:
        return AppTheme.success;
      case AppointmentStatus.cancelled:
        return AppTheme.error;
    }
  }
}
