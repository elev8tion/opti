import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../models/employee.dart';
import '../../models/shift.dart';
import '../../providers/schedule_provider.dart';
import '../../widgets/themed_dialog.dart';

class AddShiftDialog extends StatefulWidget {
  final DateTime selectedDate;
  
  const AddShiftDialog({
    super.key,
    required this.selectedDate,
  });

  @override
  State<AddShiftDialog> createState() => _AddShiftDialogState();
}

class _AddShiftDialogState extends State<AddShiftDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String? _selectedDepartment = 'Front Desk';
  Employee? _selectedEmployee;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
  double _minSkillLevel = 3.0;
  
  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
  
  String _formatTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat.jm().format(dt);
  }
  
  void _selectTime(bool isStartTime) async {
    final TimeOfDay? newTime = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _startTime : _endTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: OptiTheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (newTime != null) {
      setState(() {
        if (isStartTime) {
          _startTime = newTime;
        } else {
          _endTime = newTime;
        }
      });
    }
  }
  
  void _createShift() {
    if (_formKey.currentState!.validate() && 
        _selectedDepartment != null) {
      
      final provider = context.read<ScheduleProvider>();
      
      // Create the shift
      final shift = Shift(
        id: 'shift_${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.trim(),
        department: _selectedDepartment!,
        type: 'regular', // Default type
        location: _selectedDepartment!, // Using department as location for now
        startTime: DateTime(
          widget.selectedDate.year,
          widget.selectedDate.month,
          widget.selectedDate.day,
          _startTime.hour,
          _startTime.minute,
        ),
        endTime: DateTime(
          widget.selectedDate.year,
          widget.selectedDate.month,
          widget.selectedDate.day,
          _endTime.hour,
          _endTime.minute,
        ),
        requiredSkills: const [],
        notes: _descriptionController.text.trim(),
      );
      
      // Add shift to available shifts
      provider.addShift(shift);
      
      // If employee is selected, create assignment
      if (_selectedEmployee != null) {
        provider.assignEmployeeToShift(shift, _selectedEmployee!);
      }
      
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _selectedEmployee != null 
              ? 'Shift created and assigned to ${_selectedEmployee!.name}'
              : 'Shift created successfully',
          ),
          backgroundColor: OptiTheme.success,
        ),
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScheduleProvider>();
    final departments = <String>{'Front Desk', 'Sales', 'Warehouse', 'Customer Service'};
    for (var shift in provider.availableShifts) {
      departments.add(shift.department);
    }
    
    // Ensure selected department is in the list
    if (_selectedDepartment != null && !departments.contains(_selectedDepartment)) {
      _selectedDepartment = departments.isNotEmpty ? departments.first : null;
    }
    
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(OptiTheme.spacingLg),
              decoration: const BoxDecoration(
                color: OptiTheme.surface,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(OptiTheme.radiusStandard),
                  topRight: Radius.circular(OptiTheme.radiusStandard),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add New Shift',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: OptiTheme.spacingXs),
                  Text(
                    DateFormat('EEEE, MMMM d, y').format(widget.selectedDate),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: OptiTheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(OptiTheme.spacingLg),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Shift Name
                      TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Shift Name',
                      hintText: 'e.g., Morning Shift, Server A',
                      prefixIcon: Icon(Icons.label_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a shift name';
                      }
                      return null;
                    },
                      ),
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      // Department
                      DropdownButtonFormField<String>(
                    value: _selectedDepartment,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Department',
                      prefixIcon: Icon(Icons.business),
                    ),
                    items: [
                      ...departments.map((dept) => DropdownMenuItem(
                        value: dept,
                        child: Text(
                          dept,
                          overflow: TextOverflow.ellipsis,
                        ),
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
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a department';
                      }
                      return null;
                    },
                    onChanged: (value) async {
                      if (value == 'new') {
                        // Show dialog to add new department
                        final newDept = await _showAddDepartmentDialog();
                        if (newDept != null && newDept.isNotEmpty) {
                          setState(() {
                            departments.add(newDept);
                            _selectedDepartment = newDept;
                          });
                        } else {
                          // If cancelled, revert to previous selection
                          setState(() {
                            // Keep the current selection
                          });
                        }
                      } else if (value != null) {
                        setState(() {
                          _selectedDepartment = value;
                        });
                      }
                    },
                      ),
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      // Time Selection
                      Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _selectTime(true),
                          borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Start Time',
                              prefixIcon: Icon(Icons.access_time),
                            ),
                            child: Text(_formatTimeOfDay(_startTime)),
                          ),
                        ),
                      ),
                      const SizedBox(width: OptiTheme.spacingMd),
                      Expanded(
                        child: InkWell(
                          onTap: () => _selectTime(false),
                          borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'End Time',
                              prefixIcon: Icon(Icons.access_time_filled),
                            ),
                            child: Text(_formatTimeOfDay(_endTime)),
                          ),
                        ),
                      ),
                    ],
                      ),
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      // Assign Employee (Optional)
                      DropdownButtonFormField<Employee>(
                    value: _selectedEmployee,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Assign Employee (Optional)',
                      prefixIcon: Icon(Icons.person),
                      helperText: 'Leave empty to create unassigned shift',
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Unassigned'),
                      ),
                      ...provider.employees
                          .where((emp) => _selectedDepartment == null || 
                                         emp.department == _selectedDepartment)
                          .map((emp) => DropdownMenuItem(
                            value: emp,
                            child: SizedBox(
                              height: 48, // Fixed height to prevent overflow
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '${emp.name} - ${emp.role}',
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ),
                          )),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedEmployee = value;
                      });
                    },
                      ),
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      // Minimum Skill Level
                      Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Minimum Skill Level: ${_minSkillLevel.toStringAsFixed(1)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Slider(
                        value: _minSkillLevel,
                        min: 1,
                        max: 5,
                        divisions: 4,
                        activeColor: OptiTheme.primary,
                        onChanged: (value) {
                          setState(() {
                            _minSkillLevel = value;
                          });
                        },
                      ),
                    ],
                      ),
                      const SizedBox(height: OptiTheme.spacingMd),
                      
                      // Description (Optional)
                      TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description (Optional)',
                      hintText: 'Additional notes about this shift',
                      prefixIcon: Icon(Icons.notes),
                    ),
                    maxLines: 3,
                      ),
                      const SizedBox(height: OptiTheme.spacingLg),
                    ],
                  ),
                ),
              ),
            ),
            // Action Buttons
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(OptiTheme.spacingLg),
              decoration: const BoxDecoration(
                color: OptiTheme.surface,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(OptiTheme.radiusStandard),
                  bottomRight: Radius.circular(OptiTheme.radiusStandard),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: OptiTheme.spacingMd),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: OptiTheme.spacingMd),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _createShift,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: OptiTheme.spacingMd),
                      ),
                      child: const Text('Create Shift'),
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
  
  Future<String?> _showAddDepartmentDialog() async {
    final controller = TextEditingController();
    
    return showThemedDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Department'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Department Name',
            hintText: 'e.g., Kitchen, Front Desk',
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
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}