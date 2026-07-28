import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';
import '../../core/theme/app_theme.dart';

class PatientMedicalRecordsScreen extends StatefulWidget {
  final Appointment appointment;
  const PatientMedicalRecordsScreen({super.key, required this.appointment});

  @override
  State<PatientMedicalRecordsScreen> createState() => _PatientMedicalRecordsScreenState();
}

class _PatientMedicalRecordsScreenState extends State<PatientMedicalRecordsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _diagnosisController = TextEditingController();
  final _planController = TextEditingController();
  final _notesController = TextEditingController();
  
  // Prescriptions list
  final List<Map<String, String>> _prescriptionsList = [];
  bool _isSaving = false;

  // Controllers for Prescription Dialog
  final _medNameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _frequencyController = TextEditingController();
  final _durationController = TextEditingController();
  final _instrController = TextEditingController();

  @override
  void dispose() {
    _diagnosisController.dispose();
    _planController.dispose();
    _notesController.dispose();
    _medNameController.dispose();
    _dosageController.dispose();
    _frequencyController.dispose();
    _durationController.dispose();
    _instrController.dispose();
    super.dispose();
  }

  void _showAddPrescriptionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Prescribe Medication"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _medNameController,
                  decoration: const InputDecoration(labelText: "Medication Name"),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _dosageController,
                        decoration: const InputDecoration(labelText: "Dosage (e.g. 500mg)"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _durationController,
                        decoration: const InputDecoration(labelText: "Duration (e.g. 5 days)"),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _frequencyController,
                  decoration: const InputDecoration(labelText: "Frequency (e.g. Twice daily)"),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _instrController,
                  decoration: const InputDecoration(labelText: "Instructions (e.g. Take after meals)"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _clearPrescriptionInputs();
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final name = _medNameController.text.trim();
                final dosage = _dosageController.text.trim();
                final freq = _frequencyController.text.trim();
                final dur = _durationController.text.trim();
                final instr = _instrController.text.trim();

                if (name.isNotEmpty && dosage.isNotEmpty && freq.isNotEmpty) {
                  setState(() {
                    _prescriptionsList.add({
                      'medication_name': name,
                      'dosage': dosage,
                      'frequency': freq,
                      'duration': dur,
                      'instructions': instr,
                    });
                  });
                  _clearPrescriptionInputs();
                  Navigator.pop(context);
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  void _clearPrescriptionInputs() {
    _medNameController.clear();
    _dosageController.clear();
    _frequencyController.clear();
    _durationController.clear();
    _instrController.clear();
  }

  void _saveTreatmentRecord() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSaving = true;
      });

      final auth = Provider.of<AuthProvider>(context, listen: false);
      final dbProvider = Provider.of<DatabaseProvider>(context, listen: false);

      final treatmentId = 't-${DateTime.now().millisecondsSinceEpoch}';
      
      // 1. Create Treatment object
      final treatment = Treatment(
        id: treatmentId,
        hospitalId: widget.appointment.hospitalId,
        appointmentId: widget.appointment.id,
        patientId: widget.appointment.patientId,
        doctorId: widget.appointment.doctorId,
        diagnosis: _diagnosisController.text.trim(),
        treatmentPlan: _planController.text.trim(),
        notes: _notesController.text.trim(),
        createdAt: DateTime.now(),
      );

      // 2. Submit Treatment
      await dbProvider.createTreatment(
        treatment,
        doctorId: auth.currentDoctor?.id,
      );

      // 3. Submit Prescriptions
      for (var item in _prescriptionsList) {
        final prescription = Prescription(
          id: 'pr-${DateTime.now().millisecondsSinceEpoch}-${item['medication_name'].hashCode}',
          hospitalId: widget.appointment.hospitalId,
          treatmentId: treatmentId,
          patientId: widget.appointment.patientId,
          doctorId: widget.appointment.doctorId,
          medicationName: item['medication_name']!,
          dosage: item['dosage']!,
          frequency: item['frequency']!,
          duration: item['duration']!,
          instructions: item['instructions']!,
          createdAt: DateTime.now(),
        );
        await dbProvider.createPrescription(
          prescription,
          doctorId: auth.currentDoctor?.id,
        );
      }

      // 4. Mark appointment as completed
      await dbProvider.updateAppointmentStatus(
        widget.appointment.id,
        AppointmentStatus.completed,
        auth.hospitalId ?? '',
        doctorId: auth.currentDoctor?.id,
      );

      // 5. Append Pharmacy fees to patient's bill (if prescriptions added)
      if (_prescriptionsList.isNotEmpty) {
        try {
          final bills = dbProvider.billings.where((b) => b.appointmentId == widget.appointment.id).toList();
          if (bills.isNotEmpty) {
            final activeBill = bills.first;
            
            // Build new items list
            final newItems = List<BillingItem>.from(activeBill.billingItems);
            double rxCost = 3500.00; // Flat pre-set medication pharmacy charges
            newItems.add(BillingItem(item: "Pharmacy Medications Charges", cost: rxCost));
            
            final total = activeBill.totalAmount + rxCost;
            final net = total - activeBill.discount;

            final updatedBilling = activeBill.copyWith(
              totalAmount: total,
              netAmount: net,
              billingItems: newItems,
            );
            
            await dbProvider.createBilling(updatedBilling, doctorId: auth.currentDoctor?.id);
          }
        } catch (_) {}
      }

      setState(() {
        _isSaving = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Medical record saved and consultation completed successfully!"),
            backgroundColor: AppTheme.success,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Examine Patient"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Patient Banner
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppTheme.primary.withOpacity(0.1),
                        child: const Icon(Icons.person, color: AppTheme.primary),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.appointment.patientName ?? "Patient Profile",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            "Consultation: ${widget.appointment.departmentName ?? 'General Medicine'}",
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Diagnosis Form Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        "Clinical Assessment",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _diagnosisController,
                        decoration: const InputDecoration(
                          labelText: "Diagnosis Code / Description",
                          hintText: "e.g. Acute Malaria, Hypertension Stage 1",
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return "Please enter diagnosis details";
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _planController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: "Treatment Plan",
                          hintText: "Detail treatment actions, checkups required...",
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return "Please enter treatment plan";
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: "Additional Clinical Notes",
                          hintText: "Dietary advice, rest times, general tips...",
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Prescriptions Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Prescriptions List",
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                          ),
                          TextButton.icon(
                            onPressed: _showAddPrescriptionDialog,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text("Add Drug"),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _prescriptionsList.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16.0),
                              child: Text(
                                "No drugs prescribed. Click 'Add Drug' to build prescription sheet.",
                                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                textAlign: TextAlign.center,
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _prescriptionsList.length,
                              itemBuilder: (context, idx) {
                                final item = _prescriptionsList[idx];
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    "${item['medication_name']} (${item['dosage']})",
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  subtitle: Text(
                                    "Take: ${item['frequency']} for ${item['duration']} - ${item['instructions']}",
                                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete_outline, color: AppTheme.error),
                                    onPressed: () {
                                      setState(() {
                                        _prescriptionsList.removeAt(idx);
                                      });
                                    },
                                  ),
                                );
                              },
                            ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              ElevatedButton(
                onPressed: _isSaving ? null : _saveTreatmentRecord,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text("Save & Complete Checkup"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
