import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/database_provider.dart';
import '../../core/theme/app_theme.dart';

class PatientsListScreen extends StatelessWidget {
  const PatientsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dbProvider = Provider.of<DatabaseProvider>(context);
    final dateFormat = DateFormat("dd MMM yyyy");

    return Scaffold(
      appBar: AppBar(
        title: const Text("Patients Directory"),
      ),
      body: dbProvider.patients.isEmpty
          ? const Center(
              child: Text("No patients registered yet."),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(24.0),
              itemCount: dbProvider.patients.length,
              itemBuilder: (context, index) {
                final patient = dbProvider.patients[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16.0),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: AppTheme.success.withOpacity(0.1),
                              child: const Icon(Icons.person, size: 24, color: AppTheme.success),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    patient.name ?? "Unknown Patient",
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    patient.email ?? "",
                                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.error.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                "Blood: ${patient.bloodGroup}",
                                style: const TextStyle(
                                  color: AppTheme.error,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        _infoRow(Icons.calendar_today_outlined, "Date of Birth", dateFormat.format(patient.dateOfBirth)),
                        const SizedBox(height: 8),
                        _infoRow(Icons.face_outlined, "Gender", patient.gender),
                        const SizedBox(height: 8),
                        _infoRow(Icons.phone_outlined, "Phone", patient.phone),
                        const SizedBox(height: 8),
                        _infoRow(Icons.home_outlined, "Address", patient.address),
                        const SizedBox(height: 8),
                        _infoRow(Icons.contact_phone_outlined, "Emergency Contact", patient.emergencyContact),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppTheme.textSecondary),
        const SizedBox(width: 8),
        Text(
          "$label: ",
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
