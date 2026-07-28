import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';
import '../../models/models.dart';
import '../../core/theme/app_theme.dart';

class NursesScreen extends StatefulWidget {
  const NursesScreen({super.key});

  @override
  State<NursesScreen> createState() => _NursesScreenState();
}

class _NursesScreenState extends State<NursesScreen> {
  final _searchCtrl = TextEditingController();
  String _filterQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openNurseForm([Nurse? nurse]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => NurseFormSheet(nurse: nurse),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseProvider>();
    final auth = context.watch<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredList = db.nurses.where((nur) {
      final q = _filterQuery.toLowerCase();
      return nur.name.toLowerCase().contains(q) ||
          nur.department.toLowerCase().contains(q) ||
          nur.specialization.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("Manage Nurses", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openNurseForm(),
        icon: const Icon(Icons.add),
        label: const Text("Add Nurse"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (val) => setState(() => _filterQuery = val),
              decoration: InputDecoration(
                hintText: "Search nurse by name, spec, or dept...",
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
                          Icon(Icons.health_and_safety_outlined, size: 64, color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
                          const SizedBox(height: 16),
                          Text(
                            "No Nurses Registered",
                            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          const Text("Tap 'Add Nurse' to add to the registry.", style: TextStyle(fontSize: 13)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      itemCount: filteredList.length,
                      itemBuilder: (context, idx) {
                        final nur = filteredList[idx];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () => _openNurseForm(nur),
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 28,
                                    backgroundColor: AppTheme.secondary.withValues(alpha: 0.12),
                                    child: const Icon(Icons.health_and_safety, color: AppTheme.secondary, size: 28),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          nur.name,
                                          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "${nur.specialization} • ${nur.department} Dept",
                                          style: TextStyle(color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary, fontSize: 13),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(Icons.access_time, size: 14, color: AppTheme.secondary),
                                            const SizedBox(width: 4),
                                            Text("Shift: ${nur.shift}", style: const TextStyle(fontSize: 11)),
                                            const SizedBox(width: 12),
                                            const Icon(Icons.star_border, size: 14, color: AppTheme.warning),
                                            const SizedBox(width: 4),
                                            Text("${nur.yearsOfExperience} yrs exp", style: const TextStyle(fontSize: 11)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: AppTheme.error),
                                    onPressed: () => _confirmDelete(context, nur),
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

  void _confirmDelete(BuildContext context, Nurse nur) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Nurse"),
        content: Text("Are you sure you want to remove ${nur.name}?"),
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
              final ok = await db.deleteNurse(nur.id);
              if (ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("${nur.name} deleted successfully"), backgroundColor: AppTheme.success),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class NurseFormSheet extends StatefulWidget {
  final Nurse? nurse;
  const NurseFormSheet({super.key, this.nurse});

  @override
  State<NurseFormSheet> createState() => _NurseFormSheetState();
}

class _NurseFormSheetState extends State<NurseFormSheet> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _qualificationCtrl = TextEditingController();
  final _departmentCtrl = TextEditingController();
  final _specializationCtrl = TextEditingController();
  final _expCtrl = TextEditingController();

  String _gender = 'Female';
  String _shift = 'Morning';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.nurse != null) {
      final nur = widget.nurse!;
      _nameCtrl.text = nur.name;
      _emailCtrl.text = nur.email;
      _phoneCtrl.text = nur.phone;
      _qualificationCtrl.text = nur.qualification;
      _departmentCtrl.text = nur.department;
      _specializationCtrl.text = nur.specialization;
      _expCtrl.text = nur.yearsOfExperience.toString();
      _gender = nur.gender;
      _shift = nur.shift;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _qualificationCtrl.dispose();
    _departmentCtrl.dispose();
    _specializationCtrl.dispose();
    _expCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final auth = context.read<AuthProvider>();
    final db = context.read<DatabaseProvider>();

    final nurse = Nurse(
      id: widget.nurse?.id ?? 'nur-${DateTime.now().millisecondsSinceEpoch}',
      hospitalId: auth.hospitalId,
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      gender: _gender,
      qualification: _qualificationCtrl.text.trim(),
      department: _departmentCtrl.text.trim(),
      shift: _shift,
      specialization: _specializationCtrl.text.trim(),
      yearsOfExperience: int.tryParse(_expCtrl.text) ?? 0,
    );

    bool ok = false;
    try {
      if (widget.nurse != null) {
        ok = await db.updateNurse(nurse);
      } else {
        ok = await db.createNurse(nurse);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }

    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.nurse != null ? "Nurse profile updated" : "Nurse registered successfully"),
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
                    widget.nurse != null ? "Edit Nurse Profile" : "Register Nurse",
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

              _buildField(_nameCtrl, "Nurse Name", Icons.person),
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(child: _buildField(_emailCtrl, "Email Address", Icons.email, type: TextInputType.emailAddress)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField(_phoneCtrl, "Phone Number", Icons.phone, type: TextInputType.phone, validator: _phoneValidator)),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _gender,
                      decoration: const InputDecoration(labelText: "Gender", prefixIcon: Icon(Icons.wc)),
                      dropdownColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                      items: ['Female', 'Male', 'Other'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                      onChanged: (v) => setState(() => _gender = v ?? 'Female'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _shift,
                      decoration: const InputDecoration(labelText: "Work Shift", prefixIcon: Icon(Icons.access_time)),
                      dropdownColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                      items: ['Morning', 'Afternoon', 'Night'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (v) => setState(() => _shift = v ?? 'Morning'),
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
                ],
              ),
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
                    : Text(widget.nurse != null ? "Update Nurse Profile" : "Register Nurse"),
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
