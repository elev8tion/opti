import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/app_state_provider.dart';
import '../../core/theme.dart';
import '../../models/employee.dart';
import '../../widgets/themed_dialog.dart';
import 'add_employee_dialog.dart';
import 'edit_employee_dialog.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedDepartment;
  String? _selectedRole;
  String? _selectedAvailability;

  final List<String> _departments = ['All', 'Front Desk', 'Sales', 'Management'];
  final List<String> _roles = ['All', 'Shift Manager', 'Sales Associate', 'Cashier'];
  final List<String> _availabilityOptions = ['All', 'Available', 'Busy', 'Off'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Employee> _filterEmployees(List<Employee> employees) {
    return employees.where((employee) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!employee.name.toLowerCase().contains(query) &&
            !employee.email.toLowerCase().contains(query) &&
            !employee.role.toLowerCase().contains(query)) {
          return false;
        }
      }

      // Department filter
      if (_selectedDepartment != null && _selectedDepartment != 'All') {
        if (employee.department != _selectedDepartment) {
          return false;
        }
      }

      // Role filter
      if (_selectedRole != null && _selectedRole != 'All') {
        if (employee.role != _selectedRole) {
          return false;
        }
      }

      // Availability filter
      if (_selectedAvailability != null && _selectedAvailability != 'All') {
        final availability = _getEmployeeAvailability(employee);
        if (availability != _selectedAvailability) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  String _getEmployeeAvailability(Employee employee) {
    // Mock availability status - in real app this would come from schedule data
    final hash = employee.id.hashCode;
    if (hash % 3 == 0) return 'Available';
    if (hash % 3 == 1) return 'Busy';
    return 'Off';
  }

  Color _getAvailabilityColor(String availability) {
    switch (availability) {
      case 'Available':
        return OptiTheme.success;
      case 'Busy':
        return OptiTheme.warning;
      case 'Off':
        return OptiTheme.error;
      default:
        return OptiTheme.onSurface.withValues(alpha: 0.6);
    }
  }

  void _showEmployeeDetails(BuildContext context, Employee employee) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _EmployeeDetailsSheet(employee: employee),
    );
  }

  void _addNewEmployee() {
    showThemedDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AddEmployeeDialog(),
    );
  }
  
  static void showDeleteConfirmation(BuildContext context, Employee employee) {
    showThemedDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(OptiTheme.spacingSm),
              decoration: BoxDecoration(
                color: OptiTheme.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_outlined,
                color: OptiTheme.error,
                size: 24,
              ),
            ),
            const SizedBox(width: OptiTheme.spacingSm),
            const Text('Delete Employee'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to delete ${employee.name}?'),
            const SizedBox(height: OptiTheme.spacingMd),
            Container(
              padding: const EdgeInsets.all(OptiTheme.spacingSm),
              decoration: BoxDecoration(
                color: OptiTheme.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(OptiTheme.radiusMd),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: OptiTheme.warning,
                    size: 20,
                  ),
                  const SizedBox(width: OptiTheme.spacingSm),
                  Expanded(
                    child: Text(
                      'This action cannot be undone. All shifts assigned to this employee will need to be reassigned.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Delete the employee
              context.read<ScheduleProvider>().deleteEmployee(employee.id);
              Navigator.of(context).pop(); // Close dialog
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${employee.name} has been deleted'),
                  backgroundColor: OptiTheme.error,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: OptiTheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = context.watch<ScheduleProvider>();
    final appState = context.watch<AppStateProvider>();
    final employees = _filterEmployees(scheduleProvider.employees);

    return Scaffold(
      backgroundColor: OptiTheme.background,
      appBar: AppBar(
        title: const Text('Employees'),
        backgroundColor: OptiTheme.surface,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: Semantics(
          label: 'Back to home',
          hint: 'Navigate back to home screen',
          button: true,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () {
              context.read<AppStateProvider>().setNavigationIndex(0);
              context.go('/');
            },
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: OptiTheme.spacingMd),
            child: Center(
              child: Text(
                '${employees.length} Total',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: OptiTheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(OptiTheme.spacingMd),
            decoration: BoxDecoration(
              color: OptiTheme.surface,
              boxShadow: [
                BoxShadow(
                  color: OptiTheme.accent.withValues(alpha: 0.1),
                  offset: const Offset(0, 2),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Semantics(
              label: 'Search employees',
              hint: 'Enter text to search for employees by name, email, or role',
              textField: true,
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search employees...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? Semantics(
                          label: 'Clear search',
                          hint: 'Clear the search field',
                          button: true,
                          child: IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                                _searchQuery = '';
                              });
                            },
                          ),
                        )
                      : null,
                ),
              ),
            ),
          ),
            // Filters
            Container(
              padding: const EdgeInsets.symmetric(vertical: OptiTheme.spacingSm),
              child: SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: OptiTheme.spacingMd),
                  children: [
                    Semantics(
                      label: 'Department filter',
                      hint: 'Filter employees by department. Current selection: ${_selectedDepartment ?? 'All'}',
                      button: true,
                      child: _FilterChip(
                        label: 'Department',
                        value: _selectedDepartment ?? 'All',
                        options: _departments,
                        onChanged: (value) {
                          setState(() {
                            _selectedDepartment = value == 'All' ? null : value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: OptiTheme.spacingSm),
                    Semantics(
                      label: 'Role filter',
                      hint: 'Filter employees by role. Current selection: ${_selectedRole ?? 'All'}',
                      button: true,
                      child: _FilterChip(
                        label: 'Role',
                        value: _selectedRole ?? 'All',
                        options: _roles,
                        onChanged: (value) {
                          setState(() {
                            _selectedRole = value == 'All' ? null : value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: OptiTheme.spacingSm),
                    Semantics(
                      label: 'Availability filter',
                      hint: 'Filter employees by availability. Current selection: ${_selectedAvailability ?? 'All'}',
                      button: true,
                      child: _FilterChip(
                        label: 'Availability',
                        value: _selectedAvailability ?? 'All',
                        options: _availabilityOptions,
                        onChanged: (value) {
                          setState(() {
                            _selectedAvailability = value == 'All' ? null : value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Employee List
            Expanded(
              child: employees.isEmpty
                  ? const Center(
                      child: _EmptyEmployeesState(),
                    )
                  : _OptimizedEmployeesList(
                      employees: employees,
                      onEmployeeTap: _showEmployeeDetails,
                      getAvailability: _getEmployeeAvailability,
                      getAvailabilityColor: _getAvailabilityColor,
                    ),
            ),
          ],
        ),
      bottomNavigationBar: Semantics(
        label: 'Main navigation',
        hint: 'Navigation bar with ${appState.currentNavigationIndex == 0 ? "Home" : appState.currentNavigationIndex == 1 ? "Schedule" : appState.currentNavigationIndex == 2 ? "Employees" : "AI Chat"} selected',
        child: NavigationBar(
          selectedIndex: appState.currentNavigationIndex,
          onDestinationSelected: (index) {
            appState.setNavigationIndex(index);
            switch (index) {
              case 0:
                context.go('/');
                break;
              case 1:
                context.go('/schedule');
                break;
              case 2:
                context.go('/employees');
                break;
              case 3:
                context.go('/chat');
                break;
            }
          },
          indicatorColor: const Color(0xB60F3460),
          surfaceTintColor: Colors.transparent,
          backgroundColor: OptiTheme.surface,
          destinations: [
            NavigationDestination(
              icon: Semantics(
                label: 'Home tab',
                hint: 'Navigate to home screen',
                excludeSemantics: true,
                child: const Icon(Icons.home_outlined),
              ),
              selectedIcon: Semantics(
                label: 'Home tab selected',
                excludeSemantics: true,
                child: const Icon(Icons.home),
              ),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Semantics(
                label: 'Schedule tab',
                hint: 'Navigate to schedule screen',
                excludeSemantics: true,
                child: const Icon(Icons.calendar_today_outlined),
              ),
              selectedIcon: Semantics(
                label: 'Schedule tab selected',
                excludeSemantics: true,
                child: const Icon(Icons.calendar_today),
              ),
              label: 'Schedule',
            ),
            NavigationDestination(
              icon: Semantics(
                label: 'Employees tab',
                hint: 'Navigate to employees screen',
                excludeSemantics: true,
                child: const Icon(Icons.people_outline),
              ),
              selectedIcon: Semantics(
                label: 'Employees tab selected',
                excludeSemantics: true,
                child: const Icon(Icons.people),
              ),
              label: 'Employees',
            ),
            NavigationDestination(
              icon: Semantics(
                label: 'AI Chat tab',
                hint: 'Navigate to AI assistant chat',
                excludeSemantics: true,
                child: const Icon(Icons.chat_bubble_outline),
              ),
              selectedIcon: Semantics(
                label: 'AI Chat tab selected',
                excludeSemantics: true,
                child: const Icon(Icons.chat_bubble),
              ),
              label: 'AI Chat',
            ),
          ],
        ),
      ),
      floatingActionButton: Semantics(
        label: 'Add new employee',
        hint: 'Tap to open dialog to add a new employee',
        button: true,
        child: FloatingActionButton(
          onPressed: _addNewEmployee,
          backgroundColor: const Color(0xB60F3460),
          shape: const CircleBorder(),
          child: const Icon(
            Icons.add,
            color: OptiTheme.surface,
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _FilterChip({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: value != 'All'
          ? OptiTheme.primary.withValues(alpha: 0.1)
          : OptiTheme.surface,
      borderRadius: BorderRadius.circular(OptiTheme.radiusRound),
      child: InkWell(
        onTap: () {
          showModalBottomSheet(
            context: context,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(OptiTheme.radiusXl),
              ),
            ),
            builder: (context) => _FilterOptionsSheet(
              title: label,
              options: options,
              selectedValue: value,
              onSelected: onChanged,
            ),
          );
        },
        borderRadius: BorderRadius.circular(OptiTheme.radiusRound),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: OptiTheme.spacingLg,
            vertical: OptiTheme.spacingSm,
          ),
          decoration: BoxDecoration(
            border: Border.all(
              color: value != 'All'
                  ? OptiTheme.primary
                  : OptiTheme.onSurface.withValues(alpha: 0.2),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(OptiTheme.radiusRound),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: value != 'All'
                          ? OptiTheme.primary
                          : OptiTheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(width: OptiTheme.spacingXs),
              Icon(
                Icons.arrow_drop_down,
                size: 20,
                color: value != 'All'
                    ? OptiTheme.primary
                    : OptiTheme.onSurface.withValues(alpha: 0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterOptionsSheet extends StatelessWidget {
  final String title;
  final List<String> options;
  final String selectedValue;
  final ValueChanged<String> onSelected;

  const _FilterOptionsSheet({
    required this.title,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(OptiTheme.spacingMd),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: OptiTheme.onSurface.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: OptiTheme.spacingMd),
          Text(
            'Select $title',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: OptiTheme.spacingMd),
          ...options.map((option) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(option),
                leading: Semantics(
                  label: 'Select $option',
                  hint: option == selectedValue ? 'Currently selected' : 'Tap to select this option',
                  button: true,
                  child: Radio<String>(
                    value: option,
                    groupValue: selectedValue,
                    onChanged: (value) {
                      onSelected(value!);
                      Navigator.pop(context);
                    },
                    activeColor: OptiTheme.primary,
                  ),
                ),
                onTap: () {
                  onSelected(option);
                  Navigator.pop(context);
                },
              )),
          const SizedBox(height: OptiTheme.spacingMd),
        ],
      ),
    );
  }
}

class _EmployeeDetailsSheet extends StatelessWidget {
  final Employee employee;

  const _EmployeeDetailsSheet({required this.employee});

  String _getInitials(String name) {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, 2).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: OptiTheme.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(OptiTheme.radiusXl),
        ),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(OptiTheme.spacingMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: OptiTheme.onSurface.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: OptiTheme.spacingLg),
                // Profile Header
                Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xB60F3460).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(OptiTheme.radiusRound),
                        border: Border.all(
                          color: OptiTheme.primary.withValues(alpha: 0.3),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _getInitials(employee.name),
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: OptiTheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(width: OptiTheme.spacingMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            employee.name,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: OptiTheme.spacingXs),
                          Text(
                            employee.role,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: OptiTheme.primary,
                                ),
                          ),
                        ],
                      ),
                    ),
                    // Action Buttons
                    Semantics(
                      label: 'Edit employee',
                      hint: 'Edit ${employee.name} details',
                      button: true,
                      child: IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                          showThemedDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => EditEmployeeDialog(employee: employee),
                          );
                        },
                        icon: const Icon(Icons.edit_outlined),
                        style: IconButton.styleFrom(
                          backgroundColor: OptiTheme.primary.withValues(alpha: 0.1),
                          foregroundColor: OptiTheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: OptiTheme.spacingSm),
                    Semantics(
                      label: 'Delete employee',
                      hint: 'Delete ${employee.name} from the system',
                      button: true,
                      child: IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _EmployeesScreenState.showDeleteConfirmation(context, employee);
                        },
                        icon: const Icon(Icons.delete_outline),
                        style: IconButton.styleFrom(
                          backgroundColor: OptiTheme.error.withValues(alpha: 0.1),
                          foregroundColor: OptiTheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: OptiTheme.spacingLg),
                // Info Sections
                _InfoSection(
                  title: 'Contact Information',
                  children: [
                    _InfoRow(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: employee.email,
                    ),
                    _InfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Phone',
                      value: employee.phone,
                    ),
                  ],
                ),
                const SizedBox(height: OptiTheme.spacingLg),
                _InfoSection(
                  title: 'Work Details',
                  children: [
                    _InfoRow(
                      icon: Icons.business_outlined,
                      label: 'Department',
                      value: employee.department,
                    ),
                    _InfoRow(
                      icon: Icons.attach_money,
                      label: 'Hourly Rate',
                      value: '\$${employee.hourlyRate.toStringAsFixed(2)}',
                    ),
                    _InfoRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Join Date',
                      value: '${employee.joinDate.month}/${employee.joinDate.day}/${employee.joinDate.year}',
                    ),
                    _InfoRow(
                      icon: Icons.schedule_outlined,
                      label: 'Max Hours/Week',
                      value: '${employee.maxHoursPerWeek} hours',
                    ),
                  ],
                ),
                const SizedBox(height: OptiTheme.spacingLg),
                // Skills
                Text(
                  'Skills',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: OptiTheme.spacingSm),
                Wrap(
                  spacing: OptiTheme.spacingSm,
                  runSpacing: OptiTheme.spacingSm,
                  children: employee.skills.map((skill) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: OptiTheme.spacingMd,
                        vertical: OptiTheme.spacingSm,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xB60F3460).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(OptiTheme.radiusRound),
                        border: Border.all(
                          color: const Color(0xB60F3460),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        skill.replaceAll('_', ' ').toUpperCase(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: const Color(0xB60F3460),
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: OptiTheme.spacingLg),
                // Preferred Shifts
                Text(
                  'Preferred Shifts',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: OptiTheme.spacingSm),
                Wrap(
                  spacing: OptiTheme.spacingSm,
                  runSpacing: OptiTheme.spacingSm,
                  children: employee.preferredShifts.map((shift) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: OptiTheme.spacingMd,
                        vertical: OptiTheme.spacingSm,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xB60F3460).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(OptiTheme.radiusRound),
                        border: Border.all(
                          color: const Color(0xB60F3460),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            shift == 'morning'
                                ? Icons.wb_sunny_outlined
                                : shift == 'afternoon'
                                    ? Icons.wb_cloudy_outlined
                                    : Icons.nightlight_outlined,
                            size: 16,
                            color: const Color(0xB60F3460),
                          ),
                          const SizedBox(width: OptiTheme.spacingXs),
                          Text(
                            shift.substring(0, 1).toUpperCase() + shift.substring(1),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: const Color(0xB60F3460),
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: OptiTheme.spacingXl),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: OptiTheme.spacingSm),
        Container(
          padding: const EdgeInsets.all(OptiTheme.spacingMd),
          decoration: BoxDecoration(
            color: OptiTheme.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(OptiTheme.radiusLg),
            border: Border.all(
              color: OptiTheme.onSurface.withValues(alpha: 0.1),
              width: 1.5,
            ),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: OptiTheme.spacingXs),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: OptiTheme.primary.withValues(alpha: 0.6),
          ),
          const SizedBox(width: OptiTheme.spacingSm),
          Text(
            '$label:',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: OptiTheme.onSurface.withValues(alpha: 0.6),
                ),
          ),
          const SizedBox(width: OptiTheme.spacingSm),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

// Performance-optimized widgets
class _EmptyEmployeesState extends StatelessWidget {
  const _EmptyEmployeesState();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.people_outline,
          size: 64,
          color: OptiTheme.onSurface.withValues(alpha: 0.3),
        ),
        const SizedBox(height: OptiTheme.spacingMd),
        Text(
          'No employees found',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: OptiTheme.onSurface.withValues(alpha: 0.6),
              ),
        ),
        const SizedBox(height: OptiTheme.spacingXs),
        Text(
          'Try adjusting your filters',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: OptiTheme.onSurface.withValues(alpha: 0.4),
              ),
        ),
      ],
    );
  }
}

class _OptimizedEmployeesList extends StatelessWidget {
  final List<Employee> employees;
  final Function(BuildContext, Employee) onEmployeeTap;
  final String Function(Employee) getAvailability;
  final Color Function(String) getAvailabilityColor;

  const _OptimizedEmployeesList({
    required this.employees,
    required this.onEmployeeTap,
    required this.getAvailability,
    required this.getAvailabilityColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(OptiTheme.spacingMd),
      itemCount: employees.length,
      // Performance optimization: set itemExtent for consistent height
      itemExtent: 120.0, // Approximate height of _EmployeeCard
      // Performance optimization: add cacheExtent to pre-render more items
      cacheExtent: 300.0,
      // Performance optimization: disable accessibility for performance if not needed
      addAutomaticKeepAlives: false,
      addRepaintBoundaries: true,
      addSemanticIndexes: false,
      itemBuilder: (context, index) {
        return _OptimizedEmployeeCard(
          key: ValueKey(employees[index].id), // Use stable keys for better performance
          employee: employees[index],
          availability: getAvailability(employees[index]),
          availabilityColor: getAvailabilityColor(
            getAvailability(employees[index]),
          ),
          onTap: () => onEmployeeTap(context, employees[index]),
        );
      },
    );
  }
}

class _OptimizedEmployeeCard extends StatelessWidget {
  final Employee employee;
  final String availability;
  final Color availabilityColor;
  final VoidCallback onTap;

  const _OptimizedEmployeeCard({
    required super.key,
    required this.employee,
    required this.availability,
    required this.availabilityColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Semantics(
        label: 'Employee ${employee.name}',
        hint: '${employee.role} in ${employee.department}. Tap to view details',
        button: true,
        child: _EmployeeCardContent(
          employee: employee,
          availability: availability,
          availabilityColor: availabilityColor,
          onTap: onTap,
        ),
      ),
    );
  }
}

class _EmployeeCardContent extends StatelessWidget {
  final Employee employee;
  final String availability;
  final Color availabilityColor;
  final VoidCallback onTap;

  const _EmployeeCardContent({
    required this.employee,
    required this.availability,
    required this.availabilityColor,
    required this.onTap,
  });

  String _getInitials(String name) {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, 2).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final initials = _getInitials(employee.name);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: OptiTheme.spacingSm),
      child: Material(
        color: OptiTheme.surface,
        borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
          child: Container(
            padding: const EdgeInsets.all(OptiTheme.spacingMd),
            decoration: const BoxDecoration(
              border: Border.fromBorderSide(BorderSide(
                color: Color.fromRGBO(33, 33, 33, 0.1),
                width: 1.5,
              )),
              borderRadius: BorderRadius.all(Radius.circular(OptiTheme.radiusXl)),
            ),
            child: Row(
              children: [
                // Avatar - optimized with const decoration
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Color.fromRGBO(15, 52, 96, 0.1),
                    borderRadius: BorderRadius.all(Radius.circular(OptiTheme.radiusRound)),
                    border: Border.fromBorderSide(BorderSide(
                      color: Color.fromRGBO(15, 52, 96, 0.3),
                      width: 1.5,
                    )),
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: OptiTheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ),
                const SizedBox(width: OptiTheme.spacingMd),
                // Employee Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        employee.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: OptiTheme.spacingXs),
                      Text(
                        '${employee.role} • ${employee.department}',
                        style: const TextStyle(
                          color: Color.fromRGBO(33, 33, 33, 0.6),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: OptiTheme.spacingSm),
                      // Skills tags - limit to 3 for performance
                      _SkillsTags(skills: employee.skills.take(3).toList()),
                    ],
                  ),
                ),
                // Availability Status
                Column(
                  children: [
                    _AvailabilityChip(
                      availability: availability,
                      availabilityColor: availabilityColor,
                    ),
                    const SizedBox(height: OptiTheme.spacingSm),
                    const Icon(
                      Icons.chevron_right,
                      color: Color.fromRGBO(33, 33, 33, 0.3),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkillsTags extends StatelessWidget {
  final List<String> skills;

  const _SkillsTags({required this.skills});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: OptiTheme.spacingXs,
      runSpacing: OptiTheme.spacingXs,
      children: skills.map((skill) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: OptiTheme.spacingSm,
            vertical: 2,
          ),
          decoration: const BoxDecoration(
            color: Color.fromRGBO(15, 52, 96, 0.1),
            borderRadius: BorderRadius.all(Radius.circular(OptiTheme.radiusRound)),
          ),
          child: Text(
            skill.replaceAll('_', ' '),
            style: const TextStyle(
              color: OptiTheme.primary,
              fontSize: 10,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _AvailabilityChip extends StatelessWidget {
  final String availability;
  final Color availabilityColor;

  const _AvailabilityChip({
    required this.availability,
    required this.availabilityColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: OptiTheme.spacingSm,
        vertical: OptiTheme.spacingXs,
      ),
      decoration: BoxDecoration(
        color: availabilityColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(OptiTheme.radiusRound),
        border: Border.all(
          color: availabilityColor.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: availabilityColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: OptiTheme.spacingXs),
          Text(
            availability,
            style: TextStyle(
              color: availabilityColor,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}