import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/employee.dart';

class AuthProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  Employee? _currentUser;
  bool _isAuthenticated = false;
  
  Employee? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;
  
  Future<void> signIn(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user != null) {
        await _loadUserData(response.user!.id);
        _isAuthenticated = true;
        notifyListeners();
      }
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }
  
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
    required String department,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          'phone': phone,
          'role': role,
          'department': department,
        },
      );
      
      if (response.user != null) {
        _currentUser = Employee(
          id: response.user!.id,
          name: name,
          email: email,
          phone: phone,
          hourlyRate: 15.0,
          role: role,
          department: department,
          joinDate: DateTime.now(),
        );
        
        await _saveUserToDatabase(_currentUser!);
        _isAuthenticated = true;
        notifyListeners();
      }
    } catch (e) {
      throw Exception('Sign up failed: ${e.toString()}');
    }
  }
  
  Future<void> signOut() async {
    await _supabase.auth.signOut();
    _currentUser = null;
    _isAuthenticated = false;
    notifyListeners();
  }
  
  Future<void> _loadUserData(String userId) async {
    try {
      final response = await _supabase
          .from('employees')
          .select()
          .eq('id', userId)
          .single();
      
      _currentUser = Employee.fromJson(response);
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }
  
  Future<void> _saveUserToDatabase(Employee user) async {
    try {
      await _supabase
          .from('employees')
          .insert(user.toJson());
    } catch (e) {
      debugPrint('Error saving user to database: $e');
    }
  }
  
  Future<void> checkAuthStatus() async {
    final session = _supabase.auth.currentSession;
    if (session != null) {
      await _loadUserData(session.user.id);
      _isAuthenticated = true;
      notifyListeners();
    }
  }
}