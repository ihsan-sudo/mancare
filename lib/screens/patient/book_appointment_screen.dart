import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';
import '../../core/theme/app_theme.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  String? _selectedDepartmentId;
  String? _selectedDoctorId;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isBooking = false;

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final minute = time.minute.toString().padLeft(2, '0');
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return child!;
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _handleBooking() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please choose an appointment date"), backgroundColor: AppTheme.warning),
        );
        return;
      }
      if (_selectedTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please choose an appointment time"), backgroundColor: AppTheme.warning),
        );
        return;
      }

      setState(() {
        _isBooking = true;
      });

      final auth = Provider.of<AuthProvider>(context, listen: false);
      final dbProvider = Provider.of<DatabaseProvider>(context, listen: false);

      final appointmentId = 'apt-${DateTime.now().millisecondsSinceEpoch}';
      
      final appointment = Appointment(
        id: appointmentId,
        hospitalId: auth.hospitalId,
        patientId: auth.currentPatient!.id,
        doctorId: _selectedDoctorId!,
        appointmentDate: _selectedDate!,
        timeSlot: _formatTimeOfDay(_selectedTime!),
        status: AppointmentStatus.pending,
        notes: _notesController.text.trim(),
      );

      final success = await dbProvider.createAppointment(appointment);

      setState(() {
        _isBooking = false;
      });

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Appointment request submitted! Consultation Invoice issued."),
            backgroundColor: AppTheme.success,
          ),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(dbProvider.errorMessage ?? "Booking failed. Please try again."),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dbProvider = Provider.of<DatabaseProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Get unique departments from doctor profiles
    final departments = dbProvider.doctors
        .map((doc) => doc.department)
        .where((dept) => dept.isNotEmpty)
        .toSet()
        .toList();

    // Filter doctors based on selected department
    final filteredDoctors = dbProvider.doctors.where((doc) {
      if (_selectedDepartmentId == null) return false;
      return doc.department == _selectedDepartmentId;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Book Consultation"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Booking Information",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 16),

                      // Department Selection
                      DropdownButtonFormField<String>(
                        value: _selectedDepartmentId,
                        decoration: const InputDecoration(
                          labelText: "Select Department",
                          prefixIcon: Icon(Icons.business_outlined),
                        ),
                        items: departments.map((dept) {
                          return DropdownMenuItem(value: dept, child: Text(dept));
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedDepartmentId = val;
                            _selectedDoctorId = null; // Reset doctor choice
                          });
                        },
                        validator: (val) {
                          if (val == null || val.isEmpty) return "Please choose a department";
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Doctor Selection (Filtered by Department)
                      DropdownButtonFormField<String>(
                        value: _selectedDoctorId,
                        decoration: const InputDecoration(
                          labelText: "Select Doctor",
                          prefixIcon: Icon(Icons.medical_services_outlined),
                        ),
                        hint: Text(_selectedDepartmentId == null
                            ? "Select a department first"
                            : "Choose Doctor"),
                        items: filteredDoctors.map((doc) {
                          return DropdownMenuItem(
                            value: doc.id,
                            child: Text("${doc.name ?? 'Staff'} - ${doc.specialization}"),
                          );
                        }).toList(),
                        onChanged: _selectedDepartmentId == null
                            ? null
                            : (val) {
                                setState(() {
                                  _selectedDoctorId = val;
                                });
                              },
                        validator: (val) {
                          if (val == null || val.isEmpty) return "Please choose a doctor";
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Date Selection Button
                      InkWell(
                        onTap: _selectDate,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(
                            color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                            border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _selectedDate == null
                                    ? "Select Appointment Date"
                                    : "Scheduled: ${DateFormat('EEEE, dd MMM yyyy').format(_selectedDate!)}",
                                style: TextStyle(
                                  color: _selectedDate == null
                                      ? (isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary)
                                      : (isDark ? AppTheme.textPrimary : AppTheme.lightTextPrimary),
                                ),
                              ),
                              const Icon(Icons.calendar_today_outlined, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Time Slot Selection
                      InkWell(
                        onTap: _selectTime,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(
                            color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                            border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _selectedTime == null
                                    ? "Select Appointment Time"
                                    : "Selected Time: ${_formatTimeOfDay(_selectedTime!)}",
                                style: TextStyle(
                                  color: _selectedTime == null
                                      ? (isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary)
                                      : (isDark ? AppTheme.textPrimary : AppTheme.lightTextPrimary),
                                ),
                              ),
                              const Icon(Icons.access_time_outlined, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Symptoms Notes
                      TextFormField(
                        controller: _notesController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: "Describe Symptoms / Consultation Notes",
                          hintText: "Briefly explain the reason for your visit...",
                          prefixIcon: Padding(
                            padding: EdgeInsets.only(bottom: 30),
                            child: Icon(Icons.note_alt_outlined),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return "Please enter clinical symptoms description";
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isBooking ? null : _handleBooking,
                child: _isBooking
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text("Confirm & Submit Schedule"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
