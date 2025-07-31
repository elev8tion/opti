import 'package:flutter/material.dart';

class AppStateProvider extends ChangeNotifier {
  bool _isLoading = false;
  String _selectedDepartment = 'All';
  DateTime _selectedDate = DateTime.now();
  int _currentNavigationIndex = 0;
  
  bool get isLoading => _isLoading;
  String get selectedDepartment => _selectedDepartment;
  DateTime get selectedDate => _selectedDate;
  int get currentNavigationIndex => _currentNavigationIndex;
  
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  void setSelectedDepartment(String department) {
    _selectedDepartment = department;
    notifyListeners();
  }
  
  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }
  
  void setNavigationIndex(int index) {
    _currentNavigationIndex = index;
    notifyListeners();
  }
  
  void resetFilters() {
    _selectedDepartment = 'All';
    _selectedDate = DateTime.now();
    notifyListeners();
  }
}