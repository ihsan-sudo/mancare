import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';
import '../../models/models.dart';
import '../../core/theme/app_theme.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  AppointmentStatus? _statusFilter;

  void _openBookingForm() {
    final db = context.read<DatabaseProvider>();
    if (db.doctors.isEmpty || db.patients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Ensure you have registered at least 1 Doctor and 1 Patient before booking!"),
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
      builder: (_) => const AppointmentBookingSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseProvider>();
    final auth = context.watch<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredList = db.appointments.where((apt) {
      if (_statusFilter == null) return true;
      return apt.status == _statusFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("Bookings & Appointments", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openBookingForm,
        icon: const Icon(Icons.add),
        label: const Text("Book Appointment"),
      ),
      body: Column(
        children: [
          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _filterChip(null, "All Appointments"),
                  const SizedBox(width: 8),
                  _filterChip(AppointmentStatus.pending, "Pending"),
                  const SizedBox(width: 8),
                  _filterChip(AppointmentStatus.approved, "Approved"),
                  const SizedBox(width: 8),
                  _filterChip(AppointmentStatus.completed, "Completed"),
                  const SizedBox(width: 8),
                  _filterChip(AppointmentStatus.cancelled, "Cancelled"),
                ],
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
                          Icon(Icons.calendar_month_outlined, size: 64, color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
                          const SizedBox(height: 16),
                          Text(
                            "No Appointments Found",
                            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          const Text("Tap button to schedule a new consultation.", style: TextStyle(fontSize: 13)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      itemCount: filteredList.length,
                      itemBuilder: (context, idx) {
                        final apt = filteredList[idx];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        apt.patientName ?? "Patient Name",
                                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: _getStatusColor(apt.status).withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(12),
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
                                        const SizedBox(width: 8),
                                        IconButton(
                                          constraints: const BoxConstraints(),
                                          padding: EdgeInsets.zero,
                                          icon: const Icon(Icons.delete_outline, color: AppTheme.error, size: 20),
                                          onPressed: () => _confirmDelete(apt.id, auth.hospitalId ?? ''),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "Consultant: ${apt.doctorName} (${apt.departmentName})",
                                  style: TextStyle(color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary, fontSize: 13),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 14, color: AppTheme.primary),
                                    const SizedBox(width: 4),
                                    Text(
                                      DateFormat('yyyy-MM-dd').format(apt.appointmentDate),
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                    ),
                                    const SizedBox(width: 16),
                                    const Icon(Icons.access_time, size: 14, color: AppTheme.primary),
                                    const SizedBox(width: 4),
                                    Text(
                                      apt.timeSlot,
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                                if (apt.notes != null && apt.notes!.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    "Complaint: ${apt.notes}",
                                    style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
                                  ),
                                ],
                                const Divider(height: 24),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    if (apt.status == AppointmentStatus.pending) ...[
                                      TextButton.icon(
                                        icon: const Icon(Icons.cancel_outlined, size: 16, color: AppTheme.error),
                                        label: const Text("Cancel", style: TextStyle(color: AppTheme.error)),
                                        onPressed: () => _updateStatus(apt.id, AppointmentStatus.cancelled, auth.hospitalId),
                                      ),
                                      const SizedBox(width: 12),
                                      ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                        ),
                                        icon: const Icon(Icons.check, size: 16),
                                        label: const Text("Approve"),
                                        onPressed: () => _updateStatus(apt.id, AppointmentStatus.approved, auth.hospitalId),
                                      ),
                                    ],
                                    if (apt.status == AppointmentStatus.approved) ...[
                                      ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.success,
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                        ),
                                        icon: const Icon(Icons.done_all, size: 16),
                                        label: const Text("Mark Completed"),
                                        onPressed: () => _updateStatus(apt.id, AppointmentStatus.completed, auth.hospitalId),
                                      ),
                                    ]
                                  ],
                                ),
                              ],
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

  Widget _filterChip(AppointmentStatus? status, String label) {
    final isSelected = _statusFilter == status;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _statusFilter = status);
      },
    );
  }

  Future<void> _updateStatus(String id, AppointmentStatus status, String hospitalId) async {
    final db = context.read<DatabaseProvider>();
    final ok = await db.updateAppointmentStatus(id, status, hospitalId);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Appointment status updated to ${status.name}"), backgroundColor: AppTheme.success),
      );
    }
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

  void _confirmDelete(String id, String hospitalId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Appointment"),
        content: const Text("Are you sure you want to permanently delete this appointment record?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () async {
              Navigator.pop(context);
              final db = context.read<DatabaseProvider>();
              final ok = await db.deleteAppointment(id, hospitalId);
              if (mounted) {
                if (ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Appointment deleted successfully!"), backgroundColor: AppTheme.success),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(db.errorMessage ?? "Failed to delete appointment"), backgroundColor: AppTheme.error),
                  );
                }
              }
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}

class AppointmentBookingSheet extends StatefulWidget {
  const AppointmentBookingSheet({super.key});

  @override
  State<AppointmentBookingSheet> createState() => _AppointmentBookingSheetState();
}

class _AppointmentBookingSheetState extends State<AppointmentBookingSheet> {
  final _formKey = GlobalKey<FormState>();
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String? _selectedPatientId;
  String? _selectedDoctorId;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  bool _isSaving = false;

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final minute = time.minute.toString().padLeft(2, '0');
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  @override
  void initState() {
    super.initState();
    final db = context.read<DatabaseProvider>();
    if (db.patients.isNotEmpty) _selectedPatientId = db.patients.first.id;
    if (db.doctors.isNotEmpty) _selectedDoctorId = db.doctors.first.id;
    _dateCtrl.text = DateFormat('yyyy-MM-dd').format(_selectedDate);
    _timeCtrl.text = _formatTimeOfDay(_selectedTime);
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
        _dateCtrl.text = DateFormat('yyyy-MM-dd').format(date);
      });
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (time != null) {
      setState(() {
        _selectedTime = time;
        _timeCtrl.text = _formatTimeOfDay(time);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedPatientId == null || _selectedDoctorId == null) return;

    setState(() => _isSaving = true);
    final auth = context.read<AuthProvider>();
    final db = context.read<DatabaseProvider>();

    final apt = Appointment(
      id: 'apt-${DateTime.now().millisecondsSinceEpoch}',
      hospitalId: auth.hospitalId,
      patientId: _selectedPatientId!,
      doctorId: _selectedDoctorId!,
      appointmentDate: _selectedDate,
      timeSlot: _timeCtrl.text,
      status: AppointmentStatus.pending,
      notes: _notesCtrl.text.trim(),
    );

    bool ok = false;
    try {
      ok = await db.createAppointment(apt);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }

    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Appointment booked successfully. Consultation invoice generated!"),
          backgroundColor: AppTheme.success,
        ),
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
                    "Schedule Appointment",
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

              // Patient Selection
              DropdownButtonFormField<String>(
                value: _selectedPatientId,
                decoration: const InputDecoration(labelText: "Select Patient", prefixIcon: Icon(Icons.person)),
                dropdownColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                items: db.patients.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                onChanged: (v) => setState(() => _selectedPatientId = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              // Doctor Selection
              DropdownButtonFormField<String>(
                value: _selectedDoctorId,
                decoration: const InputDecoration(labelText: "Select Consultant", prefixIcon: Icon(Icons.medical_services)),
                dropdownColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                items: db.doctors.map((d) => DropdownMenuItem(value: d.id, child: Text("${d.name} (${d.specialization})"))).toList(),
                onChanged: (v) => setState(() => _selectedDoctorId = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _dateCtrl,
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: const InputDecoration(labelText: "Booking Date", prefixIcon: Icon(Icons.calendar_today)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _timeCtrl,
                      readOnly: true,
                      onTap: _pickTime,
                      decoration: const InputDecoration(
                        labelText: "Time Slot",
                        prefixIcon: Icon(Icons.access_time),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: "Chief Complaint / Notes",
                  prefixIcon: Icon(Icons.notes),
                ),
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
                    : const Text("Confirm Appointment Booking"),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
