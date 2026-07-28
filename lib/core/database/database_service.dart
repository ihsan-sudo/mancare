import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:healthcare/core/database/database_interface.dart';
import 'package:healthcare/core/database/local_database.dart';
import 'package:healthcare/core/database/supabase_database.dart';

class DatabaseService {
  static const String targetUrl = 'https://qdlfhgrppwcgaffmvprp.supabase.co';
  static const String targetAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFkbGZoZ3JwcHdjZ2FmZm12cHJwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODM1MDg3MDgsImV4cCI6MjA5OTA4NDcwOH0.XoGvkJpZMzcFb7KsxzyWmvCVTIM9ou_FPkP2bL5qGfY';

  static final DatabaseService instance = DatabaseService._internal();

  DatabaseService._internal();

  late DatabaseInterface _db;
  bool _isSupabaseConfigured = false;
  bool _useSupabase = false;

  DatabaseInterface get db => _db;
  bool get useSupabase => _useSupabase;
  bool get isSupabaseConfigured => _isSupabaseConfigured;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setString('supabase_url', targetUrl);
    await prefs.setString('supabase_anon_key', targetAnonKey);
    await prefs.setBool('use_supabase', true);
    
    _useSupabase = true;

    try {
      // Initialize Supabase (will throw if already initialized)
      await Supabase.initialize(
        url: targetUrl,
        anonKey: targetAnonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      _isSupabaseConfigured = true;
    } catch (e) {
      // If already initialized, that's fine - mark as configured
      if (e.toString().contains('already been initialized')) {
        _isSupabaseConfigured = true;
      } else {
        _isSupabaseConfigured = false;
        _useSupabase = false;
        await prefs.setBool('use_supabase', false);
      }
    }

    // Set active DB implementation
    if (_useSupabase && _isSupabaseConfigured) {
      _db = SupabaseDatabase();
    } else {
      _db = LocalDatabase();
    }
    
    await _db.initialize();
  }

  Future<bool> connectSupabase(String url, String anonKey) async {
    final prefs = await SharedPreferences.getInstance();
    try {
      // Re-initialize Supabase client
      await Supabase.initialize(
        url: url.trim(),
        anonKey: anonKey.trim(),
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      
      await prefs.setString('supabase_url', url.trim());
      await prefs.setString('supabase_anon_key', anonKey.trim());
      await prefs.setBool('use_supabase', true);
      
      _isSupabaseConfigured = true;
      _useSupabase = true;
      
      _db = SupabaseDatabase();
      await _db.initialize();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> disconnectSupabase() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('use_supabase', false);
    _useSupabase = false;
    
    _db = LocalDatabase();
    await _db.initialize();
  }

  Future<void> clearSupabaseCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('supabase_url');
    await prefs.remove('supabase_anon_key');
    await prefs.setBool('use_supabase', false);
    
    _isSupabaseConfigured = false;
    _useSupabase = false;
    
    _db = LocalDatabase();
    await _db.initialize();
  }
}
