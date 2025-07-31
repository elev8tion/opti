import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../models/shift.dart';
import '../models/schedule_constraints.dart';
import '../services/genetic_scheduler.dart';
import '../services/ai_assistant_service.dart';

class ScheduleProvider extends ChangeNotifier {
  final GeneticScheduler _geneticScheduler = GeneticScheduler();
  final AIAssistantService _aiAssistant = AIAssistantService();
  
  Schedule? _currentSchedule;
  List<Shift> _availableShifts = [];
  List<Employee> _employees = [];
  ScheduleConstraints _constraints = const ScheduleConstraints();
  bool _isGenerating = false;
  Map<String, dynamic>? _lastAnalysis;
  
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
      print('Error generating schedule: $e');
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
  
  void addEmployee(Employee employee) {
    _employees.add(employee);
    notifyListeners();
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
  
  Future<void> loadMockData() async {
    _employees = [
      Employee(
        id: '1',
        name: 'Sarah Johnson',
        email: 'sarah@example.com',
        phone: '555-0101',
        hourlyRate: 22.50,
        skills: const ['customer_service', 'cashier', 'management'],
        preferredShifts: const ['morning', 'afternoon'],
        role: 'Shift Manager',
        department: 'Front Desk',
        joinDate: DateTime(2022, 3, 15),
      ),
      Employee(
        id: '2',
        name: 'Mike Chen',
        email: 'mike@example.com',
        phone: '555-0102',
        hourlyRate: 18.00,
        skills: const ['customer_service', 'inventory'],
        preferredShifts: const ['afternoon', 'evening'],
        role: 'Sales Associate',
        department: 'Sales',
        joinDate: DateTime(2023, 1, 10),
      ),
      Employee(
        id: '3',
        name: 'Emily Rodriguez',
        email: 'emily@example.com',
        phone: '555-0103',
        hourlyRate: 19.50,
        skills: const ['customer_service', 'cashier'],
        preferredShifts: const ['morning'],
        role: 'Cashier',
        department: 'Front Desk',
        joinDate: DateTime(2022, 11, 20),
      ),
    ];
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    _availableShifts = [];
    for (int i = 0; i < 7; i++) {
      final date = today.add(Duration(days: i));
      
      _availableShifts.addAll([
        Shift(
          id: 'shift_${i}_1',
          name: 'Morning Shift',
          startTime: date.add(const Duration(hours: 6)),
          endTime: date.add(const Duration(hours: 14)),
          type: 'morning',
          requiredSkills: const ['customer_service'],
          location: 'Main Store',
          department: 'Front Desk',
        ),
        Shift(
          id: 'shift_${i}_2',
          name: 'Afternoon Shift',
          startTime: date.add(const Duration(hours: 14)),
          endTime: date.add(const Duration(hours: 22)),
          type: 'afternoon',
          requiredSkills: const ['customer_service'],
          location: 'Main Store',
          department: 'Sales',
        ),
        Shift(
          id: 'shift_${i}_3',
          name: 'Evening Shift',
          startTime: date.add(const Duration(hours: 16)),
          endTime: date.add(const Duration(hours: 24)),
          type: 'evening',
          requiredSkills: const ['cashier'],
          location: 'Main Store',
          department: 'Front Desk',
        ),
      ]);
    }
    
    notifyListeners();
  }
}