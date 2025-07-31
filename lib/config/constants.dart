class AppConstants {
  static const String appName = 'OPTI';
  static const String appDescription = 'Smart Workforce Scheduling';
  
  static const Duration scheduleRefreshInterval = Duration(minutes: 5);
  static const Duration sessionTimeout = Duration(minutes: 30);
  static const Duration locationUpdateInterval = Duration(minutes: 15);
  
  static const double maxDistanceForCheckIn = 100.0;
  static const int minPasswordLength = 8;
  static const int maxShiftHours = 12;
  static const int minRestHours = 8;
  
  static const Map<String, String> departments = {
    'front_desk': 'Front Desk',
    'sales': 'Sales',
    'warehouse': 'Warehouse',
    'kitchen': 'Kitchen',
    'management': 'Management',
  };
  
  static const Map<String, String> roles = {
    'employee': 'Employee',
    'supervisor': 'Supervisor',
    'shift_manager': 'Shift Manager',
    'manager': 'Manager',
    'admin': 'Admin',
  };
  
  static const Map<String, String> shiftTypes = {
    'regular': 'Regular',
    'overtime': 'Overtime',
    'holiday': 'Holiday',
    'emergency': 'Emergency',
    'training': 'Training',
  };
  
  static const Map<String, String> skills = {
    'customer_service': 'Customer Service',
    'cashier': 'Cashier',
    'inventory': 'Inventory Management',
    'stocking': 'Stocking',
    'management': 'Management',
    'sales': 'Sales',
    'training': 'Training',
  };
}