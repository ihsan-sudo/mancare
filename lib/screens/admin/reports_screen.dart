import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/database_provider.dart';
import '../../core/theme/app_theme.dart';
import '../shared/billing_screen.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dbProvider = Provider.of<DatabaseProvider>(context);
    final currencyFormat = NumberFormat.currency(symbol: "₦ ", decimalDigits: 2);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // 1. Calculate Revenue Metrics
    final totalInvoiced = dbProvider.billings.fold<double>(0, (sum, b) => sum + b.netAmount);
    final paidRevenue = dbProvider.billings.where((b) => b.paymentStatus == 'paid').fold<double>(0, (sum, b) => sum + b.netAmount);
    final unpaidRevenue = dbProvider.billings.where((b) => b.paymentStatus == 'unpaid').fold<double>(0, (sum, b) => sum + b.netAmount);
    final collectionsRate = totalInvoiced > 0 ? (paidRevenue / totalInvoiced) : 0.0;

    // 2. Appointment Volume Breakdown
    final totalAppts = dbProvider.appointments.length;
    final pendingAppts = dbProvider.appointments.where((a) => a.status == AppointmentStatus.pending).length;
    final approvedAppts = dbProvider.appointments.where((a) => a.status == AppointmentStatus.approved).length;
    final completedAppts = dbProvider.appointments.where((a) => a.status == AppointmentStatus.completed).length;
    final cancelledAppts = dbProvider.appointments.where((a) => a.status == AppointmentStatus.cancelled).length;

    // 3. Department Bookings Breakdown
    final deptBreakdown = <String, int>{};
    for (var dept in dbProvider.departments) {
      deptBreakdown[dept.name] = 0;
    }
    for (var apt in dbProvider.appointments) {
      final deptName = apt.departmentName ?? 'General Medicine';
      deptBreakdown[deptName] = (deptBreakdown[deptName] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hospital Reports"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Revenue Collections Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Revenue & Collections",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _revenueMiniCol("Total Invoiced", currencyFormat.format(totalInvoiced), AppTheme.primary),
                        _revenueMiniCol("Collected", currencyFormat.format(paidRevenue), AppTheme.success),
                        _revenueMiniCol("Outstanding", currencyFormat.format(unpaidRevenue), AppTheme.warning),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Collection Rate Summary",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: collectionsRate,
                        minHeight: 10,
                        backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
                        color: AppTheme.success,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "${(collectionsRate * 100).toStringAsFixed(1)}% of total invoices have been successfully collected.",
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Operations Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Clinic Activity (Total: $totalAppts Appointments)",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    _progressBarMetric("Pending Approval", pendingAppts, totalAppts, AppTheme.warning),
                    const SizedBox(height: 12),
                    _progressBarMetric("Approved & Scheduled", approvedAppts, totalAppts, AppTheme.success),
                    const SizedBox(height: 12),
                    _progressBarMetric("Completed Checkups", completedAppts, totalAppts, AppTheme.primary),
                    const SizedBox(height: 12),
                    _progressBarMetric("Cancelled Appointments", cancelledAppts, totalAppts, AppTheme.error),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Department breakdown Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Volume by Medical Department",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    if (totalAppts == 0)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.0),
                        child: Text("No records booked yet.", textAlign: TextAlign.center),
                      )
                    else
                      ...deptBreakdown.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: _progressBarMetric(entry.key, entry.value, totalAppts, AppTheme.secondary),
                        );
                      }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Billing registry table view
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Recent Invoices Registry",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
              ],
            ),
            const SizedBox(height: 12),
            dbProvider.billings.isEmpty
                ? const Center(child: Padding(padding: EdgeInsets.all(24.0), child: Text("No invoices issued.")))
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: dbProvider.billings.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, idx) {
                      final billing = dbProvider.billings[idx];
                      final dateStr = DateFormat("dd MMM yyyy").format(billing.createdAt);
                      final isPaid = billing.paymentStatus == 'paid';
                      return ListTile(
                        tileColor: isDark ? AppTheme.darkCard : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                        ),
                        title: Text(
                          billing.patientName ?? "Unknown Patient",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        subtitle: Text(
                          "Issued: $dateStr",
                          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              currencyFormat.format(billing.netAmount),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                            MaterialPageRoute(builder: (_) => BillingScreen(billing: billing)),
                          );
                        },
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _revenueMiniCol(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _progressBarMetric(String title, int count, int total, Color color) {
    final pct = total > 0 ? (count / total) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            Text(
              "$count (${total > 0 ? (pct * 100).toStringAsFixed(0) : 0}%)",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 6,
            backgroundColor: color.withOpacity(0.1),
            color: color,
          ),
        ),
      ],
    );
  }
}
