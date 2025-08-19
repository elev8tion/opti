import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/employee.dart';
import '../models/shift.dart';
import '../models/schedule_constraints.dart';
import '../services/genetic_scheduler.dart';
import '../services/ai_assistant_service.dart';

class ScheduleProvider extends ChangeNotifier {
  final GeneticScheduler _geneticScheduler = GeneticScheduler();
  final AIAssistantService _aiAssistant = AIAssistantService();
  final _supabase = Supabase.instance.client;
  
  Schedule? _currentSchedule;
  List<Shift> _availableShifts = [];
  List<Employee> _employees = [];
  ScheduleConstraints _constraints = const ScheduleConstraints();
  bool _isGenerating = false;
  Map<String, dynamic>? _lastAnalysis;
  
  ScheduleProvider() {
    // Load data from Supabase when provider is created
    loadDataFromSupabase();
  }
  
  Schedule? get currentSchedule => _currentSchedule;
  List<Shift> get availableShifts => _availableShifts;
  List<Employee> get employees => _employees;
  ScheduleConstraints get constraints => _constraints;
  bool get isGenerating => _isGenerating;
  Map<String, dynamic>? get lastAnalysis => _lastAnalysis;
  
  Future<void> generateSchedule({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _isGenerating = true;
    notifyListeners();
    
    try {
      _currentSchedule = await _geneticScheduler.generateOptimalSchedule(
        employees: _employees,
        shifts: _availableShifts,
        constraints: _constraints,
        startDate: startDate,
        endDate: endDate,
      );
      
      _lastAnalysis = await _aiAssistant.analyzeScheduleConflicts(
        _currentSchedule!,
        _constraints,
      );
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error generating schedule: $e');
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }
  
  Future<String> askAIAssistant(String question) async {
    if (_currentSchedule == null) {
      return 'No schedule is currently generated. Please generate a schedule first.';
    }
    
    try {
      return await _aiAssistant.explainSchedule(_currentSchedule!, question);
    } catch (e) {
      return 'Sorry, I encountered an error processing your question.';
    }
  }
  
  Future<String> processNaturalLanguageRequest(String request) async {
    try {
      return await _aiAssistant.processSchedulingRequest(
        request,
        employees: _employees,
        shifts: _availableShifts,
        constraints: _constraints,
      );
    } catch (e) {
      return 'Sorry, I couldn\'t process your request. Please try again.';
    }
  }
  
  void updateConstraints(ScheduleConstraints newConstraints) {
    _constraints = newConstraints;
    notifyListeners();
  }
  
  void addShift(Shift shift) {
    _availableShifts.add(shift);
    notifyListeners();
  }
  
  void removeShift(String shiftId) {
    _availableShifts.removeWhere((shift) => shift.id == shiftId);
    notifyListeners();
  }
  
  void updateShift(Shift updatedShift) {
    final index = _availableShifts.indexWhere((s) => s.id == updatedShift.id);
    if (index != -1) {
      _availableShifts[index] = updatedShift;
      notifyListeners();
    }
  }
  
  void addEmployee(Employee employee) async {
    try {
      // Save to Supabase
      await _supabase
          .from('employees')
          .insert({
            'id': employee.id,
            'name': employee.name,
            'email': employee.email,
            'phone': employee.phone,
            'hourly_rate': employee.hourlyRate,
            'skills': employee.skills,
            'preferred_shifts': employee.preferredShifts,
            'max_hours_per_week': employee.maxHoursPerWeek,
            'role': employee.role,
            'department': employee.department,
            'join_date': employee.joinDate.toIso8601String(),
            'profile_image_url': employee.profileImageUrl,
          });
      
      // Add to local list
      _employees.add(employee);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding employee to Supabase: $e');
    }
  }
  
  void updateEmployee(Employee updatedEmployee) {
    final index = _employees.indexWhere((e) => e.id == updatedEmployee.id);
    if (index != -1) {
      _employees[index] = updatedEmployee;
      notifyListeners();
    }
  }
  
  void deleteEmployee(String employeeId) {
    _employees.removeWhere((e) => e.id == employeeId);
    // Also remove any assignments for this employee
    if (_currentSchedule != null) {
      _currentSchedule!.assignments.removeWhere((a) => a.employee.id == employeeId);
    }
    notifyListeners();
  }
  
  List<ShiftAssignment> getEmployeeSchedule(String employeeId) {
    if (_currentSchedule == null) return [];
    
    return _currentSchedule!.assignments
        .where((assignment) => assignment.employee.id == employeeId)
        .toList()
      ..sort((a, b) => a.shift.startTime.compareTo(b.shift.startTime));
  }
  
  List<ShiftAssignment> getScheduleForDate(DateTime date) {
    if (_currentSchedule == null) return [];
    
    return _currentSchedule!.assignments.where((assignment) {
      final shiftDate = DateTime(
        assignment.shift.startTime.year,
        assignment.shift.startTime.month,
        assignment.shift.startTime.day,
      );
      final targetDate = DateTime(date.year, date.month, date.day);
      return shiftDate.isAtSameMomentAs(targetDate);
    }).toList()
      ..sort((a, b) => a.shift.startTime.compareTo(b.shift.startTime));
  }
  
  void assignEmployeeToShift(Shift shift, Employee employee) {
    _currentSchedule ??= Schedule(
      startDate: shift.startTime,
      endDate: shift.endTime,
      assignments: const [],
    );
    
    // Check if shift is already assigned
    final existingIndex = _currentSchedule!.assignments
        .indexWhere((a) => a.shift.id == shift.id);
    
    if (existingIndex == -1) {
      // Create new assignment
      final assignment = ShiftAssignment(
        shift: shift,
        employee: employee,
      );
      
      // Create new schedule with updated assignments
      final updatedAssignments = List<ShiftAssignment>.from(_currentSchedule!.assignments)
        ..add(assignment);
      
      _currentSchedule = Schedule(
        startDate: _currentSchedule!.startDate,
        endDate: _currentSchedule!.endDate,
        assignments: updatedAssignments,
      );
    } else {
      // Update existing assignment
      final updatedAssignments = List<ShiftAssignment>.from(_currentSchedule!.assignments);
      updatedAssignments[existingIndex] = ShiftAssignment(
        shift: shift,
        employee: employee,
      );
      
      _currentSchedule = Schedule(
        startDate: _currentSchedule!.startDate,
        endDate: _currentSchedule!.endDate,
        assignments: updatedAssignments,
      );
    }
    
    notifyListeners();
  }
  
  void clearAllData() {
    _employees = [];
    _availableShifts = [];
    _currentSchedule = null;
    _lastAnalysis = null;
    notifyListeners();
  }
  
  Future<void> loadDataFromSupabase() async {
    try {
      
      // Load employees
      final employeesResponse = await _supabase
          .from('employees')
          .select()
          .eq('is_active', true);
      
      _employees = (employeesResponse as List).map((data) => Employee(
        id: data['id'],
        name: data['name'],
        email: data['email'],
        phone: data['phone'],
        hourlyRate: (data['hourly_rate'] as num).toDouble(),
        skills: List<String>.from(data['skills'] ?? []),
        preferredShifts: List<String>.from(data['preferred_shifts'] ?? []),
        maxHoursPerWeek: data['max_hours_per_week'] ?? 40,
        role: data['role'],
        department: data['department'],
        joinDate: DateTime.parse(data['join_date']),
        profileImageUrl: data['profile_image_url'],
      )).toList();
      
      // Load shifts
      final shiftsResponse = await _supabase
          .from('shifts')
          .select()
          .gte('start_time', DateTime.now().toIso8601String());
      
      _availableShifts = (shiftsResponse as List).map((data) => Shift(
        id: data['id'],
        name: data['name'],
        startTime: DateTime.parse(data['start_time']),
        endTime: DateTime.parse(data['end_time']),
        type: data['type'],
        requiredSkills: List<String>.from(data['required_skills'] ?? []),
        location: data['location'],
        department: data['department'],
      )).toList();
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading data from Supabase: $e');
    }
  }
  
}