import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';

class RegisterHospitalScreen extends StatefulWidget {
  const RegisterHospitalScreen({super.key});

  @override
  State<RegisterHospitalScreen> createState() => _RegisterHospitalScreenState();
}

class _RegisterHospitalScreenState extends State<RegisterHospitalScreen> {
  final _formKey = GlobalKey<FormState>();
  int _step = 0; // 0 = Hospital Info, 1 = Admin Credentials

  // Hospital fields
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _licenseCtrl = TextEditingController();
  String _hospitalType = 'General';

  // Admin fields
  final _adminNameCtrl = TextEditingController();
  final _adminEmailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  final _hospitalTypes = ['General', 'Specialist', 'Clinic', 'Teaching', 'Private'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<AuthProvider>(context, listen: false).clearError();
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _licenseCtrl.dispose();
    _adminNameCtrl.dispose();
    _adminEmailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passwordCtrl.text != _confirmPassCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: AppTheme.warning, size: 20),
              SizedBox(width: 10),
              Text('Passwords do not match. Please verify.', style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          backgroundColor: const Color(0xFF282534),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final success = await auth.registerHospital(
      name: _nameCtrl.text,
      address: _addressCtrl.text,
      phone: _phoneCtrl.text,
      email: _emailCtrl.text,
      licenseNumber: _licenseCtrl.text,
      type: _hospitalType,
      adminName: _adminNameCtrl.text,
      adminEmail: _adminEmailCtrl.text,
      password: _passwordCtrl.text,
    );

    if (success && mounted) {
      Navigator.of(context).pushReplacementNamed('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                // Logo / Header
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(Icons.local_hospital_rounded, size: 48, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    'Register Hospital',
                    style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Create your hospital account to get started',
                    style: TextStyle(color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
                  ),
                ),
                const SizedBox(height: 32),

                // Step Indicator
                _buildStepIndicator(),
                const SizedBox(height: 24),

                if (_step == 0) ..._buildHospitalInfoFields(),
                if (_step == 1) ..._buildAdminFields(),

                if (auth.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF22202A) : const Color(0xFFF9F8FD),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? const Color(0xFF383446) : const Color(0xFFE6E4EE),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.warning.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.notification_important_rounded,
                            color: AppTheme.warning,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Notice / Status Info",
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: isDark ? Colors.white : AppTheme.lightTextPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                auth.errorMessage!.replaceAll('Exception: ', '').replaceAll('auth error: ', '').trim(),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  height: 1.4,
                                  color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Action Buttons
                Row(
                  children: [
                    if (_step > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _step = 0),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Back'),
                        ),
                      ),
                    if (_step > 0) const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: auth.isLoading
                            ? null
                            : () {
                                if (_step == 0) {
                                  if (_formKey.currentState!.validate()) {
                                    setState(() => _step = 1);
                                  }
                                } else {
                                  _register();
                                }
                              },
                        child: auth.isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(_step == 0 ? 'Continue' : 'Register Hospital'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pushReplacementNamed('/login'),
                    child: Text.rich(
                      TextSpan(
                        text: 'Already registered? ',
                        style: TextStyle(color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
                        children: const [
                          TextSpan(
                            text: 'Login',
                            style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      children: [
        _stepDot(0, 'Hospital Info'),
        Expanded(child: Container(height: 2, color: _step >= 1 ? AppTheme.primary : AppTheme.darkBorder)),
        _stepDot(1, 'Admin Account'),
      ],
    );
  }

  Widget _stepDot(int step, String label) {
    final isActive = _step >= step;
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? AppTheme.primary : Colors.transparent,
            border: Border.all(color: isActive ? AppTheme.primary : AppTheme.darkBorder, width: 2),
          ),
          child: Center(
            child: isActive
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : Text('${step + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  List<Widget> _buildHospitalInfoFields() {
    return [
      _buildField(_nameCtrl, 'Hospital Name', Icons.local_hospital, validator: _required),
      const SizedBox(height: 14),
      _buildField(_addressCtrl, 'Address', Icons.location_on, maxLines: 2, validator: _required),
      const SizedBox(height: 14),
      _buildField(_phoneCtrl, 'Phone Number', Icons.phone, keyboardType: TextInputType.phone, validator: _phoneValidator),
      const SizedBox(height: 14),
      _buildField(_emailCtrl, 'Hospital Email', Icons.email, keyboardType: TextInputType.emailAddress, validator: _required),
      const SizedBox(height: 14),
      _buildField(_licenseCtrl, 'License Number', Icons.badge, validator: _required),
      const SizedBox(height: 14),
      _buildDropdown(),
    ];
  }

  List<Widget> _buildAdminFields() {
    return [
      _buildField(_adminNameCtrl, 'Admin Full Name', Icons.person, validator: _required),
      const SizedBox(height: 14),
      _buildField(_adminEmailCtrl, 'Admin Email', Icons.email, keyboardType: TextInputType.emailAddress, validator: _required),
      const SizedBox(height: 14),
      _buildPasswordField(_passwordCtrl, 'Password', _obscurePass, () => setState(() => _obscurePass = !_obscurePass)),
      const SizedBox(height: 14),
      _buildPasswordField(_confirmPassCtrl, 'Confirm Password', _obscureConfirm, () => setState(() => _obscureConfirm = !_obscureConfirm)),
    ];
  }

  Widget _buildField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
      ),
    );
  }

  Widget _buildPasswordField(TextEditingController ctrl, String label, bool obscure, VoidCallback toggle) {
    return TextFormField(
      controller: ctrl,
      obscureText: obscure,
      validator: (v) {
        if (v == null || v.isEmpty) return 'Required';
        if (v.length < 6) return 'Minimum 6 characters';
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock, size: 20),
        suffixIcon: IconButton(
          icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, size: 20),
          onPressed: toggle,
        ),
      ),
    );
  }

  Widget _buildDropdown() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DropdownButtonFormField<String>(
      value: _hospitalType,
      decoration: const InputDecoration(
        labelText: 'Hospital Type',
        prefixIcon: Icon(Icons.category, size: 20),
      ),
      dropdownColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
      items: _hospitalTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
      onChanged: (v) => setState(() => _hospitalType = v ?? 'General'),
    );
  }

  String? _required(String? v) => (v == null || v.isEmpty) ? 'This field is required' : null;

  String? _phoneValidator(String? v) {
    if (v == null || v.isEmpty) return 'This field is required';
    final cleaned = v.trim();
    if (cleaned.length != 11) {
      return 'Phone number must be exactly 11 digits';
    }
    if (!cleaned.startsWith('09') && !cleaned.startsWith('08') && !cleaned.startsWith('07')) {
      return 'Phone number must start with 09, 08, or 07';
    }
    if (!RegExp(r'^\d+$').hasMatch(cleaned)) {
      return 'Phone number must contain digits only';
    }
    return null;
  }
}
