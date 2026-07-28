import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/database/database_service.dart';
import '../../providers/database_provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  final bool hideBackButton;
  const SettingsScreen({super.key, this.hideBackButton = false});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _urlController = TextEditingController();
  final _anonKeyController = TextEditingController();
  bool _useSupabase = false;
  bool _isConfigured = false;
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    _loadConnectionSettings();
  }

  Future<void> _loadConnectionSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _urlController.text = prefs.getString('supabase_url') ?? '';
      _anonKeyController.text = prefs.getString('supabase_anon_key') ?? '';
      _useSupabase = DatabaseService.instance.useSupabase;
      _isConfigured = DatabaseService.instance.isSupabaseConfigured;
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    _anonKeyController.dispose();
    super.dispose();
  }

  Future<void> _toggleDatabase(bool val) async {
    final dbProvider = Provider.of<DatabaseProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (val) {
      if (_isConfigured) {
        await dbProvider.connectToSupabase(_urlController.text, _anonKeyController.text);
        await authProvider.checkSession();
        setState(() {
          _useSupabase = true;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Please configure and verify your Supabase credentials first."),
            backgroundColor: AppTheme.warning,
          ),
        );
      }
    } else {
      await dbProvider.disconnectFromSupabase();
      await authProvider.checkSession();
      setState(() {
        _useSupabase = false;
      });
    }
  }

  Future<void> _testAndSaveConnection() async {
    if (_urlController.text.trim().isEmpty || _anonKeyController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter both URL and Anon Key"),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    setState(() {
      _isTesting = true;
    });

    final dbProvider = Provider.of<DatabaseProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final success = await dbProvider.connectToSupabase(
      _urlController.text.trim(),
      _anonKeyController.text.trim(),
    );

    setState(() {
      _isTesting = false;
    });

    if (success && mounted) {
      await authProvider.checkSession();
      setState(() {
        _isConfigured = true;
        _useSupabase = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Successfully connected to Supabase Cloud!"),
          backgroundColor: AppTheme.success,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Connection failed. Check credentials and internet."),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  Future<void> _clearCredentials() async {
    final dbProvider = Provider.of<DatabaseProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    await dbProvider.clearSupabaseCredentials();
    await authProvider.checkSession();
    
    setState(() {
      _urlController.clear();
      _anonKeyController.clear();
      _useSupabase = false;
      _isConfigured = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Credentials cleared. Reverted to Local Offline DB."),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings & Database Connection"),
        leading: widget.hideBackButton
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // DB Status Card
            Card(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: _useSupabase ? AppTheme.primaryGradient : AppTheme.darkGradient,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Active Database Engine",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _useSupabase ? AppTheme.success : AppTheme.warning,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _useSupabase ? "Supabase Cloud" : "Local Mock DB",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _useSupabase
                          ? "The application is currently syncing records directly with the Supabase PostgreSQL database."
                          : "The application is running in fully offline mode using simulated local SharedPreferences storage. No internet is required.",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Toggle DB Mode Switch
            Card(
              child: SwitchListTile(
                title: const Text(
                  "Use Supabase Database Connection",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  _isConfigured ? "Toggle cloud synchronization" : "Verify credentials below to enable",
                  style: const TextStyle(fontSize: 12),
                ),
                value: _useSupabase,
                activeColor: AppTheme.primary,
                onChanged: _isConfigured ? _toggleDatabase : null,
              ),
            ),
            const SizedBox(height: 24),

            // Credentials Form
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
                          "Supabase Cloud Settings",
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                        ),
                        if (_isConfigured)
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppTheme.error),
                            tooltip: "Clear Credentials",
                            onPressed: _clearCredentials,
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _urlController,
                      enabled: !_useSupabase,
                      decoration: const InputDecoration(
                        labelText: "Supabase URL",
                        prefixIcon: Icon(Icons.link),
                        hintText: "https://your-project.supabase.co",
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _anonKeyController,
                      enabled: !_useSupabase,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Supabase Anon Key",
                        prefixIcon: Icon(Icons.vpn_key_outlined),
                        hintText: "eyJhbGciOi...",
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (!_useSupabase)
                      ElevatedButton(
                        onPressed: _isTesting ? null : _testAndSaveConnection,
                        child: _isTesting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text("Verify & Connect"),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.lock_outline, size: 16, color: AppTheme.primary),
                            SizedBox(width: 8),
                            Text(
                              "Credentials locked while active. Disconnect above to edit.",
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          ],
                        ),
                      )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // About Jigawa State Polytechnic info footer
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Icon(Icons.school_outlined, size: 36, color: AppTheme.textSecondary),
                    const SizedBox(height: 8),
                    const Text(
                      "Jigawa State Polytechnic of IT, Kazaure",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const Text(
                      "Department of Computer Science",
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                    ),
                    const Text(
                      "Session: 2025/2026 Final Project Demo",
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
