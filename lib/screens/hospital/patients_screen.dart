import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';
import '../../models/models.dart';
import '../../core/theme/app_theme.dart';

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  final _searchCtrl = TextEditingController();
  String _filterQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openPatientForm([Patient? patient]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => PatientFormSheet(patient: patient),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseProvider>();
    final auth = context.watch<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredList = db.patients.where((p) {
      final q = _filterQuery.toLowerCase();
      return p.name.toLowerCase().contains(q) ||
          p.phone.contains(q) ||
          (p.bloodGroup?.toLowerCase().contains(q) ?? false);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("Manage Patients", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openPatientForm(),
        icon: const Icon(Icons.add),
        label: const Text("Add Patient"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (val) => setState(() => _filterQuery = val),
              decoration: InputDecoration(
                hintText: "Search patient by name, phone, or blood group...",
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
                          Icon(Icons.people_outline, size: 64, color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
                          const SizedBox(height: 16),
                          Text(
                            "No Patients Registered",
                            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          const Text("Tap 'Add Patient' to register a new patient.", style: TextStyle(fontSize: 13)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      itemCount: filteredList.length,
                      itemBuilder: (context, idx) {
                        final p = filteredList[idx];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () => _openPatientForm(p),
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 28,
                                    backgroundColor: AppTheme.success.withValues(alpha: 0.12),
                                    child: const Icon(Icons.person, color: AppTheme.success, size: 28),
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
                                            if (p.bloodGroup != null) ...[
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
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(Icons.medical_services_outlined, size: 14, color: AppTheme.success),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                p.allergies != null && p.allergies!.isNotEmpty ? "Allergies: ${p.allergies}" : "No allergies noted",
                                                style: const TextStyle(fontSize: 11),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (p.createdByName != null && p.createdByName!.isNotEmpty) ...[
                                          const SizedBox(height: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: AppTheme.primary.withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(Icons.attribution_outlined, size: 12, color: AppTheme.primary),
                                                const SizedBox(width: 4),
                                                Text(
                                                  "Added by: ${p.createdByName}",
                                                  style: const TextStyle(fontSize: 11, color: AppTheme.primary, fontWeight: FontWeight.w600),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: AppTheme.error),
                                    onPressed: () => _confirmDelete(context, p),
                                  ),
                                ],
                              ),
                            ),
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

  void _confirmDelete(BuildContext context, Patient p) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Patient"),
        content: Text("Are you sure you want to remove ${p.name} from records?"),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text("Delete"),
            onPressed: () async {
              Navigator.pop(ctx);
              final db = context.read<DatabaseProvider>();
              final ok = await db.deletePatient(p.id);
              if (ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("${p.name} removed"), backgroundColor: AppTheme.success),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class PatientFormSheet extends StatefulWidget {
  final Patient? patient;
  const PatientFormSheet({super.key, this.patient});

  @override
  State<PatientFormSheet> createState() => _PatientFormSheetState();
}

class _PatientFormSheetState extends State<PatientFormSheet> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _emergencyCtrl = TextEditingController();
  final _allergiesCtrl = TextEditingController();
  final _historyCtrl = TextEditingController();
  final _insuranceCtrl = TextEditingController();

  DateTime _selectedDob = DateTime(1990, 1, 1);
  String _gender = 'Male';
  String _bloodGroup = 'O+';
  final List<String> _bloods = const ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  bool _obscurePassword = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.patient != null) {
      final p = widget.patient!;
      _nameCtrl.text = p.name;
      _emailCtrl.text = p.email;
      _phoneCtrl.text = p.phone;
      _selectedDob = p.dateOfBirth;
      _dobCtrl.text = DateFormat('yyyy-MM-dd').format(p.dateOfBirth);
      _gender = p.gender;
      _bloodGroup = p.bloodGroup.isNotEmpty ? p.bloodGroup : 'O+';
      _addressCtrl.text = p.address;
      _emergencyCtrl.text = p.emergencyContact;
      _allergiesCtrl.text = p.allergies ?? '';
      _historyCtrl.text = p.medicalHistory ?? '';
      _insuranceCtrl.text = p.insuranceNumber ?? '';
    } else {
      _dobCtrl.text = DateFormat('yyyy-MM-dd').format(_selectedDob);
      _bloodGroup = 'O+';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _dobCtrl.dispose();
    _addressCtrl.dispose();
    _emergencyCtrl.dispose();
    _allergiesCtrl.dispose();
    _historyCtrl.dispose();
    _insuranceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDob,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() {
        _selectedDob = date;
        _dobCtrl.text = DateFormat('yyyy-MM-dd').format(date);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final auth = context.read<AuthProvider>();
    final db = context.read<DatabaseProvider>();

    final currentCreatorId = auth.userRole == UserRole.doctor ? auth.currentDoctor?.id : auth.hospital?.id;
    final currentCreatorName = auth.userRole == UserRole.doctor ? auth.currentDoctor?.name : '${auth.hospital?.adminName ?? "Admin"} (Hospital Admin)';

    final patient = Patient(
      id: widget.patient?.id ?? 'pat-${DateTime.now().millisecondsSinceEpoch}',
      hospitalId: auth.hospitalId,
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      dateOfBirth: _selectedDob,
      gender: _gender,
      bloodGroup: _bloodGroup,
      address: _addressCtrl.text.trim(),
      emergencyContact: _emergencyCtrl.text.trim(),
      allergies: _allergiesCtrl.text.trim(),
      medicalHistory: _historyCtrl.text.trim(),
      insuranceNumber: _insuranceCtrl.text.trim(),
      createdById: widget.patient?.createdById ?? currentCreatorId,
      createdByName: widget.patient?.createdByName ?? currentCreatorName,
    );

    bool ok = false;
    try {
      if (widget.patient != null) {
        ok = await db.updatePatient(patient);
      } else {
        ok = await db.createPatient(patient, password: 'patient123');
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }

    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.patient != null ? "Patient info updated" : "Patient registered successfully"),
          backgroundColor: AppTheme.success,
        ),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(db.errorMessage ?? "An error occurred while saving patient"),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    widget.patient != null ? "Edit Patient Details" : "Register Patient",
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

              _buildField(_nameCtrl, "Patient Full Name", Icons.person),
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(child: _buildField(_emailCtrl, "Email Address", Icons.email, type: TextInputType.emailAddress)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField(_phoneCtrl, "Phone Number", Icons.phone, type: TextInputType.phone, validator: _phoneValidator)),
                ],
              ),
              const SizedBox(height: 12),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _dobCtrl,
                      readOnly: true,
                      onTap: _pickDob,
                      decoration: const InputDecoration(labelText: "Date of Birth", prefixIcon: Icon(Icons.calendar_today)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _gender,
                      decoration: const InputDecoration(labelText: "Gender", prefixIcon: Icon(Icons.wc)),
                      dropdownColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                      items: ['Male', 'Female', 'Other'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                      onChanged: (v) => setState(() => _gender = v ?? 'Male'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _bloodGroup,
                      decoration: const InputDecoration(labelText: "Blood Group", prefixIcon: Icon(Icons.bloodtype)),
                      dropdownColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                      items: _bloods.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                      onChanged: (v) => setState(() => _bloodGroup = v ?? 'O+'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(child: _buildField(_addressCtrl, "Residential Address", Icons.location_on)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField(_emergencyCtrl, "Emergency Contact No", Icons.contact_emergency, type: TextInputType.phone, validator: _phoneValidator)),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(child: _buildField(_insuranceCtrl, "NHIS / Insurance Number", Icons.shield)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField(_allergiesCtrl, "Drug/Food Allergies", Icons.warning_amber)),
                ],
              ),
              const SizedBox(height: 12),

              _buildField(_historyCtrl, "Past Medical History / Conditions", Icons.history, maxLines: 2),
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
                    : Text(widget.patient != null ? "Update Patient Details" : "Register Patient"),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String? _phoneValidator(String? v) {
    if (v == null || v.isEmpty) return 'Required';
    final cleaned = v.trim();
    if (cleaned.length != 11) {
      return 'Exactly 11 digits';
    }
    if (!cleaned.startsWith('09') && !cleaned.startsWith('08') && !cleaned.startsWith('07')) {
      return 'Start with 09/08/07';
    }
    if (!RegExp(r'^\d+$').hasMatch(cleaned)) {
      return 'Digits only';
    }
    return null;
  }

  Widget _buildField(TextEditingController ctrl, String label, IconData icon, {int maxLines = 1, TextInputType type = TextInputType.text, FormFieldValidator<String>? validator}) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
      ),
      validator: validator ?? (v) => (v == null || v.isEmpty) ? 'Required' : null,
    );
  }
}
