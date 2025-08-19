import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/app_state_provider.dart';
import '../../core/theme.dart';
import '../../widgets/schedule_card.dart';
import '../../services/genetic_scheduler.dart';
import '../../models/employee.dart';
import '../../models/shift.dart';
import '../../widgets/themed_dialog.dart';
import 'add_shift_dialog.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

enum CalendarFormat { week, month }
enum ScheduleMode { auto, manual }

class _ScheduleScreenState extends State<ScheduleScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.week;
  ScheduleMode _scheduleMode = ScheduleMode.auto;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String? _selectedDepartment;
  String? _selectedEmployee;
  
  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    // Data is now loaded from Supabase in ScheduleProvider constructor
  }
  
  // Cache departments to avoid recomputation
  List<String>? _cachedDepartments;
  List<String> _getUniqueDepartments(ScheduleProvider provider) {
    if (_cachedDepartments == null) {
      final departments = <String>{};
      for (var shift in provider.availableShifts) {
        departments.add(shift.department);
      }
      _cachedDepartments = departments.toList()..sort();
    }
    return _cachedDepartments!;
  }
  
  List<ShiftAssignment> _getFilteredAssignments(
    List<ShiftAssignment> assignments,
  ) {
    var filtered = assignments;
    
    if (_selectedDepartment != null) {
      filtered = filtered.where((a) => 
        a.shift.department == _selectedDepartment
      ).toList();
    }
    
    if (_selectedEmployee != null) {
      filtered = filtered.where((a) => 
        a.employee.id == _selectedEmployee
      ).toList();
    }
    
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OptiTheme.background,
      appBar: AppBar(
        title: const Text('Schedule'),
        titleSpacing: 0,
        centerTitle: false,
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
          Semantics(
            label: 'Schedule options menu',
            hint: 'View more schedule options like export, publish, and filter',
            button: true,
            child: PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) {
                switch (value) {
                  case 'export':
                    _exportSchedule();
                    break;
                  case 'publish':
                    _publishSchedule();
                    break;
                  case 'filter':
                    _showFilterDialog();
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'filter',
                  child: Semantics(
                    label: 'Filter schedule',
                    hint: 'Filter schedule by department or employee',
                    button: true,
                    child: const Row(
                      children: [
                        Icon(Icons.filter_list, size: 20),
                        SizedBox(width: 8),
                        Text('Filter Schedule'),
                      ],
                    ),
                  ),
                ),
                PopupMenuItem(
                  value: 'export',
                  child: Semantics(
                    label: 'Export schedule',
                    hint: 'Export schedule to file',
                    button: true,
                    child: const Row(
                      children: [
                        Icon(Icons.download, size: 20),
                        SizedBox(width: 8),
                        Text('Export Schedule'),
                      ],
                    ),
                  ),
                ),
                PopupMenuItem(
                  value: 'publish',
                  child: Semantics(
                    label: 'Publish to team',
                    hint: 'Publish schedule to all team members',
                    button: true,
                    child: const Row(
                      children: [
                        Icon(Icons.publish, size: 20),
                        SizedBox(width: 8),
                        Text('Publish to Team'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Consumer<ScheduleProvider>(
        builder: (context, scheduleProvider, _) {
          return Column(
            children: [
              // Custom Calendar View
              _CustomCalendarWidget(
                focusedDay: _focusedDay,
                selectedDay: _selectedDay,
                calendarFormat: _calendarFormat,
                scheduleMode: _scheduleMode,
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
                onModeChanged: (mode) {
                  setState(() {
                    _scheduleMode = mode;
                  });
                },
                onPageChanged: (focusedDay) {
                  setState(() {
                    _focusedDay = focusedDay;
                  });
                },
                eventLoader: (day) {
                  final assignments = scheduleProvider.getScheduleForDate(day);
                  return assignments.isNotEmpty;
                },
              ),
              
              // Mode-specific Action Area
              _buildActionArea(scheduleProvider),
              
              // Content Area - Mode Aware
              Expanded(
                child: _buildContentArea(scheduleProvider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildActionArea(ScheduleProvider scheduleProvider) {
    // Only show action buttons in Week view to prevent overflow in Month view
    if (_calendarFormat == CalendarFormat.month) {
      return const SizedBox.shrink();
    }
    
    if (_scheduleMode == ScheduleMode.auto) {
      return _buildAutoModeActions(scheduleProvider);
    } else {
      return _buildManualModeActions(scheduleProvider);
    }
  }

  Widget _buildAutoModeActions(ScheduleProvider scheduleProvider) {
    final hasSchedule = scheduleProvider.currentSchedule != null;
    final selectedDayHasShifts = _selectedDay != null && 
        scheduleProvider.getScheduleForDate(_selectedDay!).isNotEmpty;

    if (!hasSchedule || !selectedDayHasShifts) {
      return Padding(
        padding: const EdgeInsets.all(OptiTheme.spacingMd),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: Semantics(
                label: scheduleProvider.isGenerating ? 'Generating schedule' : 'Generate optimal schedule',
                hint: scheduleProvider.isGenerating ? 'Please wait while generating optimal schedule' : 'Automatically generate an optimal schedule using AI',
                button: true,
                enabled: !scheduleProvider.isGenerating,
                child: ElevatedButton(
                  onPressed: scheduleProvider.isGenerating ? null : _generateOptimalSchedule,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xB60F3460),
                    foregroundColor: OptiTheme.surface,
                    side: const BorderSide(color: Color(0xB60F3460), width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: OptiTheme.spacingMd),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
                    ),
                  ),
                  child: scheduleProvider.isGenerating
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_awesome),
                            SizedBox(width: OptiTheme.spacingSm),
                            Text('Generate Optimal Schedule'),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildManualModeActions(ScheduleProvider scheduleProvider) {
    if (_selectedDay == null) {
      return Padding(
        padding: const EdgeInsets.all(OptiTheme.spacingMd),
        child: Container(
          padding: const EdgeInsets.all(OptiTheme.spacingLg),
          decoration: BoxDecoration(
            color: const Color(0xB60F3460).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(OptiTheme.radiusLg),
            border: Border.all(
              color: const Color(0xB60F3460).withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.touch_app,
                color: Color(0xB60F3460),
                size: 24,
              ),
              const SizedBox(width: OptiTheme.spacingSm),
              Text(
                'Select a day to start scheduling shifts',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: const Color(0xB60F3460),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(OptiTheme.spacingMd),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: 'Add shift',
              hint: 'Add a new shift for the selected day',
              button: true,
              child: ElevatedButton.icon(
                onPressed: () => _showAddShiftDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Add Shift'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xB60F3460),
                  foregroundColor: OptiTheme.surface,
                ),
              ),
            ),
          ),
          const SizedBox(width: OptiTheme.spacingSm),
          Expanded(
            child: Semantics(
              label: 'View shift suggestions',
              hint: 'Get AI-powered suggestions for optimal shift assignments',
              button: true,
              child: OutlinedButton.icon(
                onPressed: () => _showShiftSuggestions(),
                icon: const Icon(Icons.lightbulb_outline),
                label: const Text('Suggestions'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xB60F3460)),
                  foregroundColor: const Color(0xB60F3460),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentArea(ScheduleProvider scheduleProvider) {
    if (_selectedDay == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today,
              size: 64,
              color: OptiTheme.onBackground.withValues(alpha: 0.3),
            ),
            const SizedBox(height: OptiTheme.spacingMd),
            Text(
              'Select a day to view shifts',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: OptiTheme.onBackground.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: OptiTheme.spacingSm),
            Text(
              _scheduleMode == ScheduleMode.auto 
                  ? 'Use Auto mode to generate optimal schedules'
                  : 'Use Manual mode to build schedules yourself',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: OptiTheme.onBackground.withValues(alpha: 0.5),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final allAssignments = scheduleProvider.getScheduleForDate(_selectedDay!);
    final assignments = _getFilteredAssignments(allAssignments);

    if (assignments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _scheduleMode == ScheduleMode.auto ? Icons.auto_awesome : Icons.event_busy,
              size: 64,
              color: OptiTheme.onBackground.withValues(alpha: 0.3),
            ),
            const SizedBox(height: OptiTheme.spacingMd),
            Text(
              _scheduleMode == ScheduleMode.auto 
                  ? 'No optimal schedule generated yet'
                  : 'No shifts scheduled',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: OptiTheme.onBackground.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: OptiTheme.spacingSm),
            Text(
              DateFormat('EEEE, MMMM d').format(_selectedDay!),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: OptiTheme.onBackground.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(OptiTheme.spacingMd),
      itemCount: assignments.length,
      // Performance optimizations
      itemExtent: 100.0, // Approximate height of ScheduleCard
      cacheExtent: 400.0, // Pre-render more items for smooth scrolling
      addAutomaticKeepAlives: false, // Don't keep widgets alive when scrolled away
      addRepaintBoundaries: true, // Add repaint boundaries automatically
      addSemanticIndexes: false, // Disable for better performance
      itemBuilder: (context, index) {
        final assignment = assignments[index];
        return RepaintBoundary(
          key: ValueKey('schedule_${assignment.shift.id}_${assignment.employee.id}'),
          child: Padding(
            padding: const EdgeInsets.only(bottom: OptiTheme.spacingSm),
            child: _scheduleMode == ScheduleMode.manual
                ? _buildManualShiftCard(assignment)
                : _buildAutoShiftCard(assignment),
          ),
        );
      },
    );
  }

  Widget _buildAutoShiftCard(ShiftAssignment assignment) {
    return ScheduleCard(assignment: assignment);
  }

  Widget _buildManualShiftCard(ShiftAssignment assignment) {
    return DragTarget<ShiftAssignment>(
      onWillAcceptWithDetails: (details) {
        return details.data.shift.id == assignment.shift.id &&
               details.data.employee.id != assignment.employee.id;
      },
      onAcceptWithDetails: (details) {
        _swapAssignments(details.data, assignment);
      },
      builder: (context, candidateData, rejectedData) {
        return LongPressDraggable<ShiftAssignment>(
          data: assignment,
          feedback: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(OptiTheme.radiusLg),
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.9,
              child: ScheduleCard(assignment: assignment),
            ),
          ),
          childWhenDragging: Opacity(
            opacity: 0.5,
            child: ScheduleCard(assignment: assignment),
          ),
          child: candidateData.isNotEmpty
              ? Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(OptiTheme.radiusLg),
                    border: Border.all(
                      color: OptiTheme.success,
                      width: 2,
                    ),
                  ),
                  child: ScheduleCard(assignment: assignment),
                )
              : ScheduleCard(assignment: assignment),
        );
      },
    );
  }

  void _generateOptimalSchedule() async {
    final provider = context.read<ScheduleProvider>();
    
    // Check if there are employees and shifts
    if (provider.employees.isEmpty || provider.availableShifts.isEmpty) {
      await showThemedDialog(
        context: context,
        builder: (context) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(OptiTheme.spacingLg),
                  decoration: BoxDecoration(
                    color: OptiTheme.warning.withValues(alpha: 0.1),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(OptiTheme.radiusStandard),
                      topRight: Radius.circular(OptiTheme.radiusStandard),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: OptiTheme.warning.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(OptiTheme.radiusMd),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.info_outline,
                            color: OptiTheme.warning,
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: OptiTheme.spacingMd),
                      const Expanded(
                        child: Text(
                          'Cannot Generate Schedule',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Content
                Padding(
                  padding: const EdgeInsets.all(OptiTheme.spacingLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'To generate an optimal schedule, you need:',
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: OptiTheme.spacingMd),
                      _buildRequirementItem(
                        icon: Icons.people_outline,
                        text: 'At least one employee',
                        isComplete: provider.employees.isNotEmpty,
                      ),
                      const SizedBox(height: OptiTheme.spacingSm),
                      _buildRequirementItem(
                        icon: Icons.schedule,
                        text: 'At least one shift to assign',
                        isComplete: provider.availableShifts.isNotEmpty,
                      ),
                      const SizedBox(height: OptiTheme.spacingLg),
                      Text(
                        'Please add employees and create shifts using the buttons below or navigate to the respective screens.',
                        style: TextStyle(
                          fontSize: 14,
                          color: OptiTheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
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
                      if (provider.employees.isEmpty)
                        TextButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            context.go('/employees');
                          },
                          icon: const Icon(Icons.person_add),
                          label: const Text('Add Employees'),
                        ),
                      const SizedBox(width: OptiTheme.spacingSm),
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return;  // Exit the method after showing the error dialog
    }
    
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          margin: const EdgeInsets.all(OptiTheme.spacingLg),
          constraints: const BoxConstraints(maxWidth: 300),
          decoration: BoxDecoration(
            color: OptiTheme.surface,
            borderRadius: BorderRadius.circular(OptiTheme.radiusLg),
            boxShadow: [
              BoxShadow(
                color: OptiTheme.accent.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(OptiTheme.spacingXl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: OptiTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(OptiTheme.radiusRound),
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                    ),
                  ),
                ),
                const SizedBox(height: OptiTheme.spacingLg),
                const Text(
                  'Generating Schedule',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: OptiTheme.spacingSm),
                Text(
                  'Optimizing shifts...',
                  style: TextStyle(
                    fontSize: 14,
                    color: OptiTheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    
    final startDate = _focusedDay.subtract(const Duration(days: 7));
    final endDate = _focusedDay.add(const Duration(days: 14));
    
    try {
      await provider.generateSchedule(
        startDate: startDate,
        endDate: endDate,
      );
      
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Optimal schedule generated successfully!'),
            backgroundColor: OptiTheme.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating schedule: ${e.toString()}'),
            backgroundColor: OptiTheme.error,
          ),
        );
      }
    }
  }


  void _showAddShiftDialog() {
    if (_selectedDay == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a day first'),
          backgroundColor: OptiTheme.warning,
        ),
      );
      return;
    }
    
    showThemedDialog(
      context: context,
      builder: (context) => AddShiftDialog(
        selectedDate: _selectedDay!,
      ),
    );
  }

  void _showShiftSuggestions() {
    if (_selectedDay == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a day first'),
          backgroundColor: OptiTheme.warning,
        ),
      );
      return;
    }
    
    final provider = context.read<ScheduleProvider>();
    
    // Get available employees for the selected day
    final availableEmployees = provider.employees.where((emp) {
      // Check if employee has any assignments on this day
      final dayAssignments = provider.getScheduleForDate(_selectedDay!)
          .where((a) => a.employee.id == emp.id);
      return dayAssignments.isEmpty;
    }).toList();
    
    // Get unassigned shifts for the selected day
    final dayShifts = provider.availableShifts.where((shift) {
      final shiftDate = DateTime(
        shift.startTime.year,
        shift.startTime.month,
        shift.startTime.day,
      );
      final targetDate = DateTime(
        _selectedDay!.year,
        _selectedDay!.month,
        _selectedDay!.day,
      );
      return shiftDate.isAtSameMomentAs(targetDate);
    }).toList();
    
    final unassignedShifts = dayShifts.where((shift) {
      final assignments = provider.getScheduleForDate(_selectedDay!);
      return !assignments.any((a) => a.shift.id == shift.id);
    }).toList();
    
    showThemedDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(OptiTheme.spacingLg),
                decoration: BoxDecoration(
                  color: OptiTheme.primary.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(OptiTheme.radiusStandard),
                    topRight: Radius.circular(OptiTheme.radiusStandard),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: OptiTheme.primary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(OptiTheme.radiusMd),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.auto_awesome,
                          color: OptiTheme.primary,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: OptiTheme.spacingMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Shift Suggestions',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            DateFormat('EEEE, MMMM d').format(_selectedDay!),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: OptiTheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: OptiTheme.spacingMd),
              
              if (unassignedShifts.isEmpty) ...[
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(OptiTheme.spacingXl),
                    child: Column(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 64,
                          color: OptiTheme.success,
                        ),
                        SizedBox(height: OptiTheme.spacingMd),
                        Text(
                          'All shifts are assigned!',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: OptiTheme.spacingLg),
                  child: Text(
                    'Unassigned Shifts (${unassignedShifts.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: OptiTheme.spacingMd),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: OptiTheme.spacingLg),
                    itemCount: unassignedShifts.length,
                    itemBuilder: (context, index) {
                      final shift = unassignedShifts[index];
                      final suggestedEmployees = _getSuggestedEmployees(
                        shift,
                        availableEmployees,
                        provider,
                      );
                      
                      return Container(
                        margin: const EdgeInsets.only(bottom: OptiTheme.spacingMd),
                        decoration: BoxDecoration(
                          color: OptiTheme.surface,
                          borderRadius: BorderRadius.circular(OptiTheme.radiusLg),
                          border: Border.all(
                            color: OptiTheme.primary.withValues(alpha: 0.1),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: OptiTheme.accent.withValues(alpha: 0.05),
                              offset: const Offset(0, 2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            dividerColor: Colors.transparent,
                          ),
                          child: ExpansionTile(
                            tilePadding: const EdgeInsets.all(OptiTheme.spacingMd),
                            childrenPadding: const EdgeInsets.only(
                              left: OptiTheme.spacingMd,
                              right: OptiTheme.spacingMd,
                              bottom: OptiTheme.spacingMd,
                            ),
                            leading: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: OptiTheme.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(OptiTheme.radiusMd),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.schedule,
                                  color: OptiTheme.primary,
                                  size: 24,
                                ),
                              ),
                            ),
                            title: Text(
                              shift.name,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: OptiTheme.spacingXs),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 16,
                                    color: OptiTheme.onSurface.withValues(alpha: 0.6),
                                  ),
                                  const SizedBox(width: OptiTheme.spacingXs),
                                  Text(
                                    '${DateFormat.jm().format(shift.startTime)} - ${DateFormat.jm().format(shift.endTime)}',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: OptiTheme.onSurface.withValues(alpha: 0.6),
                                    ),
                                  ),
                                  const SizedBox(width: OptiTheme.spacingSm),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: OptiTheme.spacingSm,
                                      vertical: OptiTheme.spacingXs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: OptiTheme.accent.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(OptiTheme.radiusRound),
                                    ),
                                    child: Text(
                                      shift.department,
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: OptiTheme.accent,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            children: [
                              if (suggestedEmployees.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.all(OptiTheme.spacingMd),
                                  child: Container(
                                    padding: const EdgeInsets.all(OptiTheme.spacingMd),
                                    decoration: BoxDecoration(
                                      color: OptiTheme.onSurface.withValues(alpha: 0.05),
                                      borderRadius: BorderRadius.circular(OptiTheme.radiusMd),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.info_outline,
                                          color: OptiTheme.onSurface.withValues(alpha: 0.5),
                                          size: 20,
                                        ),
                                        const SizedBox(width: OptiTheme.spacingSm),
                                        const Text(
                                          'No available employees match this shift',
                                          style: TextStyle(fontStyle: FontStyle.italic),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                ...suggestedEmployees.map((emp) => Container(
                                  margin: const EdgeInsets.only(bottom: OptiTheme.spacingSm),
                                  decoration: BoxDecoration(
                                    color: OptiTheme.onSurface.withValues(alpha: 0.02),
                                    borderRadius: BorderRadius.circular(OptiTheme.radiusMd),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: OptiTheme.spacingMd,
                                      vertical: OptiTheme.spacingXs,
                                    ),
                                    leading: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: OptiTheme.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(OptiTheme.radiusRound),
                                      ),
                                      child: Center(
                                        child: Text(
                                          emp.name.split(' ').map((n) => n[0]).take(2).join(),
                                          style: const TextStyle(
                                            color: OptiTheme.primary,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      emp.name,
                                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${emp.role} • ${emp.department}',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: OptiTheme.onSurface.withValues(alpha: 0.6),
                                      ),
                                    ),
                                    trailing: ElevatedButton(
                                      onPressed: () {
                                        provider.assignEmployeeToShift(shift, emp);
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('Assigned ${emp.name} to ${shift.name}'),
                                            backgroundColor: OptiTheme.success,
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: OptiTheme.primary,
                                        foregroundColor: OptiTheme.onPrimary,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: OptiTheme.spacingMd,
                                          vertical: OptiTheme.spacingSm,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
                                        ),
                                      ),
                                      child: const Text('Assign'),
                                    ),
                                  ),
                                )),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              
              Container(
                padding: const EdgeInsets.all(OptiTheme.spacingLg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: OptiTheme.spacingLg,
                          vertical: OptiTheme.spacingMd,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
                        ),
                      ),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildRequirementItem({
    required IconData icon,
    required String text,
    required bool isComplete,
  }) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isComplete 
              ? OptiTheme.success.withValues(alpha: 0.1)
              : OptiTheme.onSurface.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(OptiTheme.radiusRound),
          ),
          child: Center(
            child: Icon(
              isComplete ? Icons.check_circle : icon,
              color: isComplete ? OptiTheme.success : OptiTheme.onSurface.withValues(alpha: 0.5),
              size: 18,
            ),
          ),
        ),
        const SizedBox(width: OptiTheme.spacingMd),
        Text(
          text,
          style: TextStyle(
            fontSize: 15,
            color: isComplete ? OptiTheme.onSurface : OptiTheme.onSurface.withValues(alpha: 0.5),
            decoration: isComplete ? TextDecoration.lineThrough : null,
          ),
        ),
      ],
    );
  }

  List<Employee> _getSuggestedEmployees(
    Shift shift,
    List<Employee> availableEmployees,
    ScheduleProvider provider,
  ) {
    // Filter employees who can work this shift
    return availableEmployees.where((emp) {
      // Check department match
      if (emp.department != shift.department) return false;
      
      // Check if employee has required skills
      if (shift.requiredSkills.isNotEmpty) {
        final hasRequiredSkills = shift.requiredSkills.every(
          (skill) => emp.skills.contains(skill),
        );
        if (!hasRequiredSkills) return false;
      }
      
      // Check if shift type matches employee preferences
      if (emp.preferredShifts.isNotEmpty) {
        if (!emp.preferredShifts.contains(shift.type)) {
          return false;
        }
      }
      
      return true;
    }).toList()
      ..sort((a, b) {
        // Sort by skill match score
        final aScore = a.skills.where((s) => shift.requiredSkills.contains(s)).length;
        final bScore = b.skills.where((s) => shift.requiredSkills.contains(s)).length;
        return bScore.compareTo(aScore);
      });
  }
  
  void _showFilterDialog() {
    final provider = context.read<ScheduleProvider>();
    final departments = _getUniqueDepartments(provider);
    
    showThemedDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filter Schedule'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Department filter
              DropdownButtonFormField<String>(
                value: _selectedDepartment,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Department',
                  prefixIcon: Icon(Icons.business),
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('All Departments'),
                  ),
                  ...departments.map((dept) => DropdownMenuItem(
                    value: dept,
                    child: Text(dept),
                  )),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedDepartment = value;
                  });
                },
              ),
              const SizedBox(height: OptiTheme.spacingMd),
              // Employee filter
              DropdownButtonFormField<String>(
                value: _selectedEmployee,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Employee',
                  prefixIcon: Icon(Icons.person),
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('All Employees'),
                  ),
                  ...provider.employees.map((emp) => DropdownMenuItem(
                    value: emp.id,
                    child: Text(emp.name),
                  )),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedEmployee = value;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedDepartment = null;
                  _selectedEmployee = null;
                });
                Navigator.pop(context);
              },
              child: const Text('Clear'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xB60F3460),
                foregroundColor: OptiTheme.onPrimary,
              ),
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );
  }
  
  
  void _swapAssignments(ShiftAssignment from, ShiftAssignment to) {
    // Here you would implement the logic to swap employee assignments
    // For now, we'll just show a snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Swapped ${from.employee.name} with ${to.employee.name}',
        ),
        backgroundColor: OptiTheme.success,
      ),
    );
  }
  
  void _exportSchedule() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Exporting schedule...'),
        backgroundColor: OptiTheme.primary,
      ),
    );
  }
  
  void _publishSchedule() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Publishing schedule to team...'),
        backgroundColor: OptiTheme.success,
      ),
    );
  }
}

class _CustomCalendarWidget extends StatelessWidget {
  final DateTime focusedDay;
  final DateTime? selectedDay;
  final CalendarFormat calendarFormat;
  final ScheduleMode scheduleMode;
  final Function(DateTime selectedDay, DateTime focusedDay) onDaySelected;
  final Function(CalendarFormat format) onFormatChanged;
  final Function(ScheduleMode mode) onModeChanged;
  final Function(DateTime focusedDay) onPageChanged;
  final bool Function(DateTime day) eventLoader;

  const _CustomCalendarWidget({
    required this.focusedDay,
    required this.selectedDay,
    required this.calendarFormat,
    required this.scheduleMode,
    required this.onDaySelected,
    required this.onFormatChanged,
    required this.onModeChanged,
    required this.onPageChanged,
    required this.eventLoader,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        decoration: const BoxDecoration(
          color: OptiTheme.surface,
          boxShadow: [
            BoxShadow(
              blurRadius: 8,
              color: Color.fromRGBO(15, 52, 96, 0.15),
              offset: Offset(0, 4),
            ),
          ],
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(OptiTheme.radiusXl),
            bottomRight: Radius.circular(OptiTheme.radiusXl),
          ),
          border: Border.fromBorderSide(BorderSide(
            color: Color.fromRGBO(15, 52, 96, 0.2),
            width: 2,
          )),
        ),
        child: Column(
          children: [
            // Header with month/year and navigation
            RepaintBoundary(
              child: _CalendarHeader(
                focusedDay: focusedDay,
                onPageChanged: onPageChanged,
              ),
            ),
            
            // View Toggle and Mode Toggle - same row with spacing
            RepaintBoundary(
              child: _CalendarControls(
                calendarFormat: calendarFormat,
                scheduleMode: scheduleMode,
                onFormatChanged: onFormatChanged,
                onModeChanged: onModeChanged,
              ),
            ),
            
            // Calendar Grid
            RepaintBoundary(
              child: calendarFormat == CalendarFormat.month 
                ? _buildMonthView() 
                : _buildWeekView(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthView() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OptiTheme.spacingMd,
        0,
        OptiTheme.spacingMd,
        OptiTheme.spacingMd,
      ),
      child: Column(
        children: [
          // Day labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                .map((day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: TextStyle(
                            color: OptiTheme.onSurface.withValues(alpha: 0.6),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: OptiTheme.spacingSm),
          // Calendar days
          _buildCalendarGrid(),
        ],
      ),
    );
  }

  Widget _buildWeekView() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OptiTheme.spacingMd,
        0,
        OptiTheme.spacingMd,
        OptiTheme.spacingMd,
      ),
      child: Column(
        children: [
          // Day labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                .map((day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: TextStyle(
                            color: OptiTheme.onSurface.withValues(alpha: 0.6),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: OptiTheme.spacingSm),
          // Week days
          _buildWeekGrid(),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final daysInMonth = _getDaysInMonth();
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: daysInMonth.length,
      itemBuilder: (context, index) {
        final date = daysInMonth[index];
        return _buildDayCell(date);
      },
    );
  }

  Widget _buildWeekGrid() {
    final weekDays = _getWeekDays();
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: weekDays.length,
      itemBuilder: (context, index) {
        final date = weekDays[index];
        return _buildDayCell(date);
      },
    );
  }

  Widget _buildDayCell(DateTime date) {
    final isSelected = selectedDay != null && _isSameDay(selectedDay!, date);
    final isToday = _isSameDay(DateTime.now(), date);
    final hasEvents = eventLoader(date);
    final isCurrentMonth = date.month == focusedDay.month;
    
    return GestureDetector(
      onTap: () => onDaySelected(date, date),
      child: Container(
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xB60F3460), Color(0x8A0F3460)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : isToday
                  ? LinearGradient(
                      colors: [
                        const Color(0xB60F3460).withValues(alpha: 0.3),
                        const Color(0xB60F3460).withValues(alpha: 0.1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
          borderRadius: BorderRadius.circular(OptiTheme.radiusMd),
          border: Border.all(
            color: isSelected
                ? const Color(0xB60F3460)
                : isToday
                    ? const Color(0xB60F3460).withValues(alpha: 0.5)
                    : OptiTheme.onSurface.withValues(alpha: 0.1),
            width: isSelected || isToday ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Text(
                '${date.day}',
                style: TextStyle(
                  color: isSelected
                      ? OptiTheme.onPrimary
                      : isCurrentMonth
                          ? OptiTheme.onSurface
                          : OptiTheme.onSurface.withValues(alpha: 0.4),
                  fontWeight: isSelected || isToday ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 14,
                ),
              ),
            ),
            if (hasEvents)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isSelected ? OptiTheme.onPrimary : const Color(0xB60F3460),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<DateTime> _getDaysInMonth() {
    final firstDayOfMonth = DateTime(focusedDay.year, focusedDay.month, 1);
    final lastDayOfMonth = DateTime(focusedDay.year, focusedDay.month + 1, 0);
    final firstDayOfCalendar = firstDayOfMonth.subtract(Duration(days: firstDayOfMonth.weekday % 7));
    
    final days = <DateTime>[];
    for (int i = 0; i < 42; i++) {
      days.add(firstDayOfCalendar.add(Duration(days: i)));
      if (days.length >= 35 && days.last.isAfter(lastDayOfMonth)) break;
    }
    
    return days;
  }

  List<DateTime> _getWeekDays() {
    final startOfWeek = focusedDay.subtract(Duration(days: focusedDay.weekday % 7));
    return List.generate(7, (index) => startOfWeek.add(Duration(days: index)));
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _ModeToggleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  
  const _ModeToggleButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: OptiTheme.spacingSm,
          vertical: OptiTheme.spacingXs,
        ),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xB60F3460) : Colors.transparent,
          borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? OptiTheme.onPrimary : const Color(0xB60F3460),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isSelected ? OptiTheme.onPrimary : const Color(0xB60F3460),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewToggleButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  
  const _ViewToggleButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: OptiTheme.spacingMd,
          vertical: OptiTheme.spacingSm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xB60F3460) : Colors.transparent,
          borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isSelected ? OptiTheme.onPrimary : const Color(0xB60F3460),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// Performance-optimized calendar components
class _CalendarHeader extends StatelessWidget {
  final DateTime focusedDay;
  final Function(DateTime) onPageChanged;

  const _CalendarHeader({
    required this.focusedDay,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(OptiTheme.spacingMd),
      child: Row(
        children: [
          // Month and Year
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    DateFormat('MMMM').format(focusedDay),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xB60F3460),
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: OptiTheme.spacingSm),
                Text(
                  DateFormat('y').format(focusedDay),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: OptiTheme.onSurface.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // Navigation buttons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _NavigationButton(
                icon: Icons.chevron_left_rounded,
                onPressed: () {
                  final newDate = DateTime(focusedDay.year, focusedDay.month - 1);
                  onPageChanged(newDate);
                },
              ),
              const SizedBox(width: OptiTheme.spacingSm),
              _NavigationButton(
                icon: Icons.chevron_right_rounded,
                onPressed: () {
                  final newDate = DateTime(focusedDay.year, focusedDay.month + 1);
                  onPageChanged(newDate);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavigationButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _NavigationButton({
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        border: Border.fromBorderSide(BorderSide(
          color: Color(0xB60F3460),
          width: 1.5,
        )),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: const Color(0xB60F3460),
          size: 20,
        ),
      ),
    );
  }
}

class _CalendarControls extends StatelessWidget {
  final CalendarFormat calendarFormat;
  final ScheduleMode scheduleMode;
  final Function(CalendarFormat) onFormatChanged;
  final Function(ScheduleMode) onModeChanged;

  const _CalendarControls({
    required this.calendarFormat,
    required this.scheduleMode,
    required this.onFormatChanged,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OptiTheme.spacingMd, 
        0, 
        OptiTheme.spacingMd, 
        OptiTheme.spacingMd,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // View Toggle (Week/Month)
          Container(
            decoration: const BoxDecoration(
              color: Color.fromRGBO(15, 52, 96, 0.1),
              borderRadius: BorderRadius.all(Radius.circular(OptiTheme.radiusXl)),
              border: Border.fromBorderSide(BorderSide(
                color: Color.fromRGBO(15, 52, 96, 0.3),
                width: 1.5,
              )),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ViewToggleButton(
                  label: 'Week',
                  isSelected: calendarFormat == CalendarFormat.week,
                  onTap: () => onFormatChanged(CalendarFormat.week),
                ),
                _ViewToggleButton(
                  label: 'Month',
                  isSelected: calendarFormat == CalendarFormat.month,
                  onTap: () => onFormatChanged(CalendarFormat.month),
                ),
              ],
            ),
          ),
          // Mode Toggle (Auto/Manual)
          Container(
            decoration: const BoxDecoration(
              color: Color.fromRGBO(15, 52, 96, 0.1),
              borderRadius: BorderRadius.all(Radius.circular(OptiTheme.radiusXl)),
              border: Border.fromBorderSide(BorderSide(
                color: Color.fromRGBO(15, 52, 96, 0.3),
                width: 1.5,
              )),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ModeToggleButton(
                  icon: Icons.auto_awesome,
                  label: 'Auto',
                  isSelected: scheduleMode == ScheduleMode.auto,
                  onTap: () => onModeChanged(ScheduleMode.auto),
                ),
                _ModeToggleButton(
                  icon: Icons.edit_calendar,
                  label: 'Manual',
                  isSelected: scheduleMode == ScheduleMode.manual,
                  onTap: () => onModeChanged(ScheduleMode.manual),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}