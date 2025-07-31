import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../models/employee.dart';
import '../../providers/schedule_provider.dart';

class EditEmployeeDialog extends StatefulWidget {
  final Employee employee;
  
  const EditEmployeeDialog({
    super.key,
    required this.employee,
  });

  @override
  State<EditEmployeeDialog> createState() => _EditEmployeeDialogState();
}

class _EditEmployeeDialogState extends State<EditEmployeeDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _hourlyRateController;
  late final TextEditingController _maxHoursController;
  
  late String _selectedDepartment;
  late String _selectedRole;
  late List<String> _selectedSkills;
  late List<String> _selectedPreferredShifts;
  bool _isLoading = false;
  
  List<String> _departments = ['Front Desk', 'Sales', 'Management', 'Maintenance', 'Warehouse', 'Customer Service'];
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
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.employee.name);
    _emailController = TextEditingController(text: widget.employee.email);
    _phoneController = TextEditingController(text: widget.employee.phone);
    _hourlyRateController = TextEditingController(text: widget.employee.hourlyRate.toStringAsFixed(2));
    _maxHoursController = TextEditingController(text: widget.employee.maxHoursPerWeek.toString());
    _selectedDepartment = widget.employee.department;
    _selectedRole = widget.employee.role;
    _selectedSkills = List<String>.from(widget.employee.skills);
    _selectedPreferredShifts = List<String>.from(widget.employee.preferredShifts);
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _hourlyRateController.dispose();
    _maxHoursController.dispose();
    super.dispose();
  }
  
  void _updateEmployee() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final updatedEmployee = widget.employee.copyWith(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        role: _selectedRole,
        department: _selectedDepartment,
        skills: _selectedSkills,
        preferredShifts: _selectedPreferredShifts,
        maxHoursPerWeek: int.parse(_maxHoursController.text),
        hourlyRate: double.parse(_hourlyRateController.text),
      );
      
      // Update in provider
      if (mounted) {
        context.read<ScheduleProvider>().updateEmployee(updatedEmployee);
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${updatedEmployee.name} updated successfully!'),
            backgroundColor: OptiTheme.success,
          ),
        );
        
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating employee: $e'),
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
              decoration: BoxDecoration(
                color: const Color(0xB60F3460),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(OptiTheme.radiusXl),
                  topRight: Radius.circular(OptiTheme.radiusXl),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.edit,
                    color: OptiTheme.onPrimary,
                  ),
                  const SizedBox(width: OptiTheme.spacingSm),
                  Text(
                    'Edit Employee',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: OptiTheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => Navigator.of(context).pop(),
                      child: const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Icon(Icons.close, color: OptiTheme.onPrimary, size: 20),
                      ),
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
                      
                      TextFormField(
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
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      TextFormField(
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
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      TextFormField(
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
                      const SizedBox(height: OptiTheme.spacingLg),
                      
                      // Work Information
                      Text(
                        'Work Information',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      DropdownButtonFormField<String>(
                        value: _selectedDepartment,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Department',
                          prefixIcon: Icon(Icons.business),
                        ),
                        items: [
                          ..._departments.map((dept) => DropdownMenuItem(
                            value: dept,
                            child: Text(dept),
                          )),
                          const DropdownMenuItem(
                            value: 'new',
                            child: Row(
                              children: [
                                Icon(Icons.add, size: 16),
                                SizedBox(width: 4),
                                Text('Add New Department'),
                              ],
                            ),
                          ),
                        ],
                        onChanged: (value) async {
                          if (value == 'new') {
                            final newDept = await _showAddDepartmentDialog();
                            if (newDept != null && newDept.isNotEmpty) {
                              setState(() {
                                _departments.add(newDept);
                                _selectedDepartment = newDept;
                              });
                            }
                          } else if (value != null) {
                            setState(() => _selectedDepartment = value);
                          }
                        },
                      ),
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      DropdownButtonFormField<String>(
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
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _hourlyRateController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Hourly',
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
                                labelText: 'Max H',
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
                          return FilterChip(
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
                          return FilterChip(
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
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: OptiTheme.spacingSm),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _updateEmployee,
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
                        : const Text('Update Employee'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Future<String?> _showAddDepartmentDialog() async {
    final controller = TextEditingController();
    
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Department'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Department Name',
            hintText: 'e.g., Kitchen, Human Resources',
          ),
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onSubmitted: (value) {
            final dept = value.trim();
            if (dept.isNotEmpty) {
              Navigator.pop(context, dept);
            }
          },
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final dept = controller.text.trim();
              if (dept.isNotEmpty) {
                Navigator.pop(context, dept);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xB60F3460),
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}