import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';
import '../../models/models.dart';
import '../../core/theme/app_theme.dart';

class TreatmentsScreen extends StatefulWidget {
  const TreatmentsScreen({super.key});

  @override
  State<TreatmentsScreen> createState() => _TreatmentsScreenState();
}

class _TreatmentsScreenState extends State<TreatmentsScreen> {
  final _searchCtrl = TextEditingController();
  String _filterQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _confirmDelete(BuildContext context, Treatment t) {
    final auth = context.read<AuthProvider>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Medical Record"),
        content: Text("Are you sure you want to delete the medical record for ${t.patientName ?? 'this patient'}? This will also delete any associated prescriptions."),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text("Delete"),
            onPressed: () async {
              Navigator.pop(ctx);
              final db = context.read<DatabaseProvider>();
              final ok = await db.deleteTreatment(t.id, auth.hospitalId);
              if (ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Medical record deleted successfully"), backgroundColor: AppTheme.success),
                );
              } else if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(db.errorMessage ?? "Failed to delete medical record"), backgroundColor: AppTheme.error),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  void _openTreatmentForm() {
    final db = context.read<DatabaseProvider>();
    if (db.doctors.isEmpty || db.patients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Ensure you have registered at least 1 Doctor and 1 Patient before adding medical records!"),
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
      builder: (_) => const TreatmentFormSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseProvider>();
    final auth = context.watch<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredList = db.treatments.where((t) {
      final q = _filterQuery.toLowerCase();
      return (t.patientName ?? '').toLowerCase().contains(q) ||
          (t.doctorName ?? '').toLowerCase().contains(q) ||
          t.diagnosis.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("Medical Records & Diagnosis", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openTreatmentForm,
        icon: const Icon(Icons.add_moderator),
        label: const Text("New Medical Record"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (val) => setState(() => _filterQuery = val),
              decoration: InputDecoration(
                hintText: "Search records by patient name, doctor or diagnosis...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _filterQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _filterQuery = '');
                        },
                      )
                    : null,
              ),
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: () => db.refreshAllData(auth.hospitalId),
              child: filteredList.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.history_edu_outlined, size: 64, color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
                          const SizedBox(height: 16),
                          Text(
                            "No Medical Records Found",
                            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          const Text("Tap button to create a new diagnosis record.", style: TextStyle(fontSize: 13)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      itemCount: filteredList.length,
                      itemBuilder: (context, idx) {
                        final t = filteredList[idx];
                        final listPrescriptions = db.prescriptions.where((p) => p.treatmentId == t.id).toList();

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ExpansionTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.purple.withValues(alpha: 0.12),
                              child: const Icon(Icons.health_and_safety_outlined, color: Colors.purple),
                            ),
                            title: Text(
                              t.patientName ?? "Patient Name",
                              style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text("Diagnosis: ${t.diagnosis} • ${DateFormat('yyyy-MM-dd').format(t.createdAt)}"),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: AppTheme.error),
                                  onPressed: () => _confirmDelete(context, t),
                                  tooltip: "Delete record",
                                ),
                                const Icon(Icons.expand_more),
                              ],
                            ),
                            childrenPadding: const EdgeInsets.all(16),
                            expandedAlignment: Alignment.topLeft,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Consulting Doctor:",
                                    style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary, fontSize: 13),
                                  ),
                                  Text(t.doctorName ?? "Doctor Name", style: const TextStyle(fontSize: 13)),
                                  const SizedBox(height: 12),
                                  Text(
                                    "Treatment Plan:",
                                    style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary, fontSize: 13),
                                  ),
                                  Text(t.treatmentPlan, style: const TextStyle(fontSize: 13)),
                                  if (t.notes != null && t.notes!.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    const Text(
                                      "Clinical Notes:",
                                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13),
                                    ),
                                    Text(t.notes!, style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic)),
                                  ],
                                  if (listPrescriptions.isNotEmpty) ...[
                                    const Divider(height: 24),
                                    Text(
                                      "Prescribed Medications:",
                                      style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.secondary, fontSize: 13),
                                    ),
                                    const SizedBox(height: 6),
                                    ...listPrescriptions.map((rx) => Padding(
                                      padding: const EdgeInsets.only(bottom: 8.0),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Icon(Icons.medication, size: 16, color: AppTheme.secondary),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              "${rx.medicationName} (${rx.dosage}) - ${rx.frequency} for ${rx.duration}. Instruction: ${rx.instructions ?? 'None'}",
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
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class TreatmentFormSheet extends StatefulWidget {
  const TreatmentFormSheet({super.key});

  @override
  State<TreatmentFormSheet> createState() => _TreatmentFormSheetState();
}

class _TreatmentFormSheetState extends State<TreatmentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _diagnosisCtrl = TextEditingController();
  final _planCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  // Prescription fields
  final _medNameCtrl = TextEditingController();
  final _dosageCtrl = TextEditingController();
  final _freqCtrl = TextEditingController();
  final _durCtrl = TextEditingController();
  final _instCtrl = TextEditingController();

  String? _selectedPatientId;
  String? _selectedDoctorId;
  String? _selectedAppointmentId;

  bool _addPrescription = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final db = context.read<DatabaseProvider>();
    if (db.patients.isNotEmpty) _selectedPatientId = db.patients.first.id;
    if (db.doctors.isNotEmpty) _selectedDoctorId = db.doctors.first.id;
    
    // Filter pending/approved appointments for defaults
    final openAppts = db.appointments.where((a) => a.status != AppointmentStatus.completed).toList();
    if (openAppts.isNotEmpty) {
      _selectedAppointmentId = openAppts.first.id;
    }
  }

  @override
  void dispose() {
    _diagnosisCtrl.dispose();
    _planCtrl.dispose();
    _notesCtrl.dispose();
    _medNameCtrl.dispose();
    _dosageCtrl.dispose();
    _freqCtrl.dispose();
    _durCtrl.dispose();
    _instCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedPatientId == null || _selectedDoctorId == null) return;

    setState(() => _isSaving = true);
    final auth = context.read<AuthProvider>();
    final db = context.read<DatabaseProvider>();

    final treatmentId = 'tr-${DateTime.now().millisecondsSinceEpoch}';
    final treatment = Treatment(
      id: treatmentId,
      hospitalId: auth.hospitalId,
      appointmentId: _selectedAppointmentId ?? 'direct-record',
      patientId: _selectedPatientId!,
      doctorId: _selectedDoctorId!,
      diagnosis: _diagnosisCtrl.text.trim(),
      treatmentPlan: _planCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      createdAt: DateTime.now(),
    );

    bool ok = false;
    try {
      ok = await db.createTreatment(treatment);
      if (ok) {
        // Create prescription inline if selected
        if (_addPrescription && _medNameCtrl.text.isNotEmpty) {
          final rx = Prescription(
            id: 'rx-${DateTime.now().millisecondsSinceEpoch}',
            hospitalId: auth.hospitalId,
            treatmentId: treatmentId,
            patientId: _selectedPatientId!,
            doctorId: _selectedDoctorId!,
            medicationName: _medNameCtrl.text.trim(),
            dosage: _dosageCtrl.text.trim(),
            frequency: _freqCtrl.text.trim(),
            duration: _durCtrl.text.trim(),
            instructions: _instCtrl.text.trim(),
            createdAt: DateTime.now(),
          );
          await db.createPrescription(rx);
        }

        // Mark the corresponding appointment as Completed
        if (_selectedAppointmentId != null) {
          await db.updateAppointmentStatus(_selectedAppointmentId!, AppointmentStatus.completed, auth.hospitalId);
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }

    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Medical record registered. Status of booking auto-completed!"), backgroundColor: AppTheme.success),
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
                  Text(
                    "New Medical Record",
                    style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedPatientId,
                      decoration: const InputDecoration(labelText: "Patient", prefixIcon: Icon(Icons.person)),
                      dropdownColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                      items: db.patients.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                      onChanged: (v) => setState(() => _selectedPatientId = v),
                      validator: (v) => v == null ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedDoctorId,
                      decoration: const InputDecoration(labelText: "Consultant", prefixIcon: Icon(Icons.medical_services)),
                      dropdownColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                      items: db.doctors.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name))).toList(),
                      onChanged: (v) => setState(() => _selectedDoctorId = v),
                      validator: (v) => v == null ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _diagnosisCtrl,
                decoration: const InputDecoration(labelText: "Diagnosis / Clinical Condition", prefixIcon: Icon(Icons.search)),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _planCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: "Treatment / Clinical Plan", prefixIcon: Icon(Icons.receipt_long)),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _notesCtrl,
                decoration: const InputDecoration(labelText: "Extra Notes", prefixIcon: Icon(Icons.notes)),
              ),
              const SizedBox(height: 16),

              // Toggle Prescription Addition
              CheckboxListTile(
                title: const Text("Write prescription now", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                secondary: const Icon(Icons.medication, color: AppTheme.secondary),
                value: _addPrescription,
                onChanged: (v) => setState(() => _addPrescription = v ?? false),
              ),

              if (_addPrescription) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _buildField(_medNameCtrl, "Medication Name")),
                    const SizedBox(width: 12),
                    Expanded(child: _buildField(_dosageCtrl, "Dosage (e.g. 500mg)")),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildField(_freqCtrl, "Frequency (e.g. 2x Daily)")),
                    const SizedBox(width: 12),
                    Expanded(child: _buildField(_durCtrl, "Duration (e.g. 5 Days)")),
                  ],
                ),
                const SizedBox(height: 12),
                _buildField(_instCtrl, "Instructions (e.g. Take after meals)"),
              ],
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text("Save Medical Record & Complete Appt"),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label) {
    return TextFormField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
      ),
    );
  }
}
