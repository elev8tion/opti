import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme.dart';
import '../../models/employee.dart';
import '../../providers/schedule_provider.dart';

class AddEmployeeDialog extends StatefulWidget {
  const AddEmployeeDialog({super.key});

  @override
  State<AddEmployeeDialog> createState() => _AddEmployeeDialogState();
}

class _AddEmployeeDialogState extends State<AddEmployeeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _hourlyRateController = TextEditingController(text: '15.00');
  final _maxHoursController = TextEditingController(text: '40');
  
  String _selectedDepartment = 'Front Desk';
  String _selectedRole = 'Cashier';
  final List<String> _selectedSkills = [];
  final List<String> _selectedPreferredShifts = [];
  bool _isLoading = false;
  
  final List<String> _departments = ['Front Desk', 'Sales', 'Management', 'Maintenance'];
  final List<String> _roles = ['Cashier', 'Sales Associate', 'Shift Manager', 'Assistant Manager'];
  final List<String> _availableSkills = [
    'Customer Service',
    'Cash Handling',
    'Inventory Management',
    'Team Leadership',
    'Opening Procedures',
    'Closing Procedures',
    'Product Knowledge',
    'POS Systems',
  ];
  final List<String> _shiftTypes = ['Morning', 'Afternoon', 'Evening', 'Weekend'];
  
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _hourlyRateController.dispose();
    _maxHoursController.dispose();
    super.dispose();
  }
  
  void _addEmployee() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final newEmployee = Employee(
        id: const Uuid().v4(),
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        role: _selectedRole,
        department: _selectedDepartment,
        skills: _selectedSkills,
        unavailableDates: const [], // Will be set up later
        preferredShifts: _selectedPreferredShifts,
        maxHoursPerWeek: int.parse(_maxHoursController.text),
        hourlyRate: double.parse(_hourlyRateController.text),
        joinDate: DateTime.now(),
      );
      
      // Add to provider
      if (mounted) {
        context.read<ScheduleProvider>().addEmployee(newEmployee);
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${newEmployee.name} added successfully!'),
            backgroundColor: OptiTheme.success,
          ),
        );
        
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding employee: $e'),
            backgroundColor: OptiTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(OptiTheme.spacingMd),
              decoration: const BoxDecoration(
                color: Color(0xB60F3460),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(OptiTheme.radiusXl),
                  topRight: Radius.circular(OptiTheme.radiusXl),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.person_add,
                    color: OptiTheme.onPrimary,
                  ),
                  const SizedBox(width: OptiTheme.spacingSm),
                  Text(
                    'Add New Employee',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: OptiTheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Semantics(
                    label: 'Close dialog',
                    hint: 'Close the add employee dialog',
                    button: true,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: OptiTheme.onPrimary),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),
            
            // Form
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(OptiTheme.spacingMd),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Basic Information
                      Text(
                        'Basic Information',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      Semantics(
                        label: 'Full name input field',
                        hint: 'Enter the employee full name',
                        textField: true,
                        child: TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Name is required';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      Semantics(
                        label: 'Email input field',
                        hint: 'Enter the employee email address',
                        textField: true,
                        child: TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Email is required';
                            }
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      Semantics(
                        label: 'Phone number input field',
                        hint: 'Enter the employee phone number',
                        textField: true,
                        child: TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Phone Number',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Phone number is required';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: OptiTheme.spacingLg),
                      
                      // Work Information
                      Text(
                        'Work Information',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      Semantics(
                        label: 'Department selection dropdown',
                        hint: 'Select employee department. Current selection: $_selectedDepartment',
                        button: true,
                        child: DropdownButtonFormField<String>(
                          value: _selectedDepartment,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Department',
                            prefixIcon: Icon(Icons.business),
                          ),
                          items: _departments.map((dept) {
                            return DropdownMenuItem(
                              value: dept,
                              child: Text(dept),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => _selectedDepartment = value!);
                          },
                        ),
                      ),
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      Semantics(
                        label: 'Role selection dropdown',
                        hint: 'Select employee role. Current selection: $_selectedRole',
                        button: true,
                        child: DropdownButtonFormField<String>(
                          value: _selectedRole,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Role',
                            prefixIcon: Icon(Icons.work_outline),
                          ),
                          items: _roles.map((role) {
                            return DropdownMenuItem(
                              value: role,
                              child: Text(role),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => _selectedRole = value!);
                          },
                        ),
                      ),
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _hourlyRateController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Hourly Rate',
                                prefixIcon: Icon(Icons.attach_money),
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required';
                                }
                                final rate = double.tryParse(value);
                                if (rate == null || rate <= 0) {
                                  return 'Invalid rate';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: OptiTheme.spacingMd),
                          Expanded(
                            child: TextFormField(
                              controller: _maxHoursController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Max Hours/Week',
                                prefixIcon: Icon(Icons.schedule),
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required';
                                }
                                final hours = int.tryParse(value);
                                if (hours == null || hours <= 0 || hours > 80) {
                                  return 'Invalid';
                                }
                                return null;
                              },
                            ),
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
                        children: _availableSkills.map((skill) {
                          final isSelected = _selectedSkills.contains(skill);
                          return Semantics(
                            label: '$skill skill',
                            hint: isSelected ? 'Selected. Tap to deselect' : 'Not selected. Tap to select',
                            button: true,
                            selected: isSelected,
                            child: FilterChip(
                              label: Text(skill),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedSkills.add(skill);
                                  } else {
                                    _selectedSkills.remove(skill);
                                  }
                                });
                              },
                              selectedColor: const Color(0xB60F3460),
                              checkmarkColor: OptiTheme.onPrimary,
                              labelStyle: TextStyle(
                                color: isSelected ? OptiTheme.onPrimary : OptiTheme.onSurface,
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
                        children: _shiftTypes.map((shift) {
                          final isSelected = _selectedPreferredShifts.contains(shift);
                          return Semantics(
                            label: '$shift shift preference',
                            hint: isSelected ? 'Selected. Tap to deselect' : 'Not selected. Tap to select',
                            button: true,
                            selected: isSelected,
                            child: FilterChip(
                              label: Text(shift),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedPreferredShifts.add(shift);
                                  } else {
                                    _selectedPreferredShifts.remove(shift);
                                  }
                                });
                              },
                              selectedColor: const Color(0xB60F3460),
                              checkmarkColor: OptiTheme.onPrimary,
                              labelStyle: TextStyle(
                                color: isSelected ? OptiTheme.onPrimary : OptiTheme.onSurface,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Actions
            Container(
              padding: const EdgeInsets.all(OptiTheme.spacingMd),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: OptiTheme.onSurface.withValues(alpha: 0.1),
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Semantics(
                    label: 'Cancel',
                    hint: 'Cancel adding employee and close dialog',
                    button: true,
                    enabled: !_isLoading,
                    child: TextButton(
                      onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: OptiTheme.spacingSm),
                  Semantics(
                    label: _isLoading ? 'Adding employee' : 'Add employee button',
                    hint: _isLoading ? 'Please wait while adding employee' : 'Add the employee with entered information',
                    button: true,
                    enabled: !_isLoading,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _addEmployee,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xB60F3460),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(OptiTheme.onPrimary),
                              ),
                            )
                          : const Text('Add Employee'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}