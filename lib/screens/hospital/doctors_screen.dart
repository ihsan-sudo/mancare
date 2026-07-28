import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';
import '../../models/models.dart';
import '../../core/theme/app_theme.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  final _searchCtrl = TextEditingController();
  String _filterQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openDoctorForm([Doctor? doctor]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DoctorFormSheet(doctor: doctor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseProvider>();
    final auth = context.watch<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredList = db.doctors.where((doc) {
      final q = _filterQuery.toLowerCase();
      return doc.name.toLowerCase().contains(q) ||
          doc.specialization.toLowerCase().contains(q) ||
          doc.department.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("Manage Doctors", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openDoctorForm(),
        icon: const Icon(Icons.add),
        label: const Text("Add Doctor"),
      ),
      body: Column(
        children: [
          // Search & Filter Panel
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (val) => setState(() => _filterQuery = val),
              decoration: InputDecoration(
                hintText: "Search doctor by name, spec, or dept...",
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
                          Icon(Icons.medical_services_outlined, size: 64, color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
                          const SizedBox(height: 16),
                          Text(
                            "No Doctors Registered",
                            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          const Text("Tap 'Add Doctor' to add to the registry.", style: TextStyle(fontSize: 13)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      itemCount: filteredList.length,
                      itemBuilder: (context, idx) {
                        final doc = filteredList[idx];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () => _openDoctorForm(doc),
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 28,
                                    backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                                    child: const Icon(Icons.medical_services, color: AppTheme.primary, size: 28),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          doc.name,
                                          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "${doc.specialization} • ${doc.department}",
                                          style: TextStyle(color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary, fontSize: 13),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(Icons.badge, size: 14, color: AppTheme.primary),
                                            const SizedBox(width: 4),
                                            Text("License: ${doc.licenseNumber}", style: const TextStyle(fontSize: 11)),
                                            const SizedBox(width: 12),
                                            const Icon(Icons.monetization_on, size: 14, color: AppTheme.success),
                                            const SizedBox(width: 4),
                                            Text("Fee: ₦${doc.consultationFee.toStringAsFixed(0)}", style: const TextStyle(fontSize: 11)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: AppTheme.error),
                                    onPressed: () => _confirmDelete(context, doc),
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

  void _confirmDelete(BuildContext context, Doctor doc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Doctor"),
        content: Text("Are you sure you want to remove ${doc.name} from registry?"),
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
              final ok = await db.deleteDoctor(doc.id);
              if (ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("${doc.name} deleted successfully"), backgroundColor: AppTheme.success),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class DoctorFormSheet extends StatefulWidget {
  final Doctor? doctor;
  const DoctorFormSheet({super.key, this.doctor});

  @override
  State<DoctorFormSheet> createState() => _DoctorFormSheetState();
}

class _DoctorFormSheetState extends State<DoctorFormSheet> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _specializationCtrl = TextEditingController();
  final _qualificationCtrl = TextEditingController();
  final _licenseCtrl = TextEditingController();
  final _departmentCtrl = TextEditingController();
  final _expCtrl = TextEditingController();
  final _feeCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();

  String _gender = 'Male';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.doctor != null) {
      final doc = widget.doctor!;
      _nameCtrl.text = doc.name;
      _emailCtrl.text = doc.email;
      _phoneCtrl.text = doc.phone;
      _specializationCtrl.text = doc.specialization;
      _qualificationCtrl.text = doc.qualification;
      _licenseCtrl.text = doc.licenseNumber;
      _departmentCtrl.text = doc.department;
      _expCtrl.text = doc.yearsOfExperience.toString();
      _feeCtrl.text = doc.consultationFee.toString();
      _bioCtrl.text = doc.bio;
      _gender = doc.gender;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _specializationCtrl.dispose();
    _qualificationCtrl.dispose();
    _licenseCtrl.dispose();
    _departmentCtrl.dispose();
    _expCtrl.dispose();
    _feeCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final auth = context.read<AuthProvider>();
    final db = context.read<DatabaseProvider>();

    final doc = Doctor(
      id: widget.doctor?.id ?? 'doc-${DateTime.now().millisecondsSinceEpoch}',
      hospitalId: auth.hospitalId,
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      gender: _gender,
      specialization: _specializationCtrl.text.trim(),
      qualification: _qualificationCtrl.text.trim(),
      licenseNumber: _licenseCtrl.text.trim(),
      department: _departmentCtrl.text.trim(),
      yearsOfExperience: int.tryParse(_expCtrl.text) ?? 0,
      consultationFee: double.tryParse(_feeCtrl.text) ?? 0.0,
      bio: _bioCtrl.text.trim(),
      availabilityHours: widget.doctor?.availabilityHours ?? {
        'Monday': ['09:00 - 13:00'],
        'Wednesday': ['09:00 - 13:00'],
      },
    );

    bool ok = false;
    try {
      if (widget.doctor != null) {
        ok = await db.updateDoctor(doc);
      } else {
        ok = await db.createDoctor(doc, password: 'doctor123');
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }

    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.doctor != null ? "Doctor updated" : "Doctor registered successfully with credentials!"),
          backgroundColor: AppTheme.success,
        ),
      );
      Navigator.pop(context);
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
                    widget.doctor != null ? "Edit Doctor Profile" : "Register Doctor Account",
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

              _buildField(_nameCtrl, "Doctor Name (e.g. Dr. Joe)", Icons.person),
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(child: _buildField(_emailCtrl, "Doctor Email Address", Icons.email, type: TextInputType.emailAddress)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField(_phoneCtrl, "Phone Number", Icons.phone, type: TextInputType.phone, validator: _phoneValidator)),
                ],
              ),
              const SizedBox(height: 12),

              // Doctor Portal password removed per requirements (default is doctor123)

              Row(
                children: [
                  Expanded(child: _buildField(_licenseCtrl, "MDCN License No", Icons.badge)),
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
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(child: _buildField(_specializationCtrl, "Specialization", Icons.workspace_premium)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField(_qualificationCtrl, "Qualifications", Icons.school)),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(child: _buildField(_departmentCtrl, "Department", Icons.business)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField(_expCtrl, "Years Experience", Icons.timeline, type: TextInputType.number)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField(_feeCtrl, "Consulting Fee (₦)", Icons.payments, type: TextInputType.number)),
                ],
              ),
              const SizedBox(height: 12),

              _buildField(_bioCtrl, "Brief Biography", Icons.info_outline, maxLines: 3),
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
                    : Text(widget.doctor != null ? "Update Doctor Profile" : "Register Doctor"),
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
