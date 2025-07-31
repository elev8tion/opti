import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme.dart';
import '../services/genetic_scheduler.dart';

class ScheduleCard extends StatelessWidget {
  final ShiftAssignment assignment;
  
  const ScheduleCard({
    super.key,
    required this.assignment,
  });
  
  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('h:mm a');
    final shift = assignment.shift;
    final employee = assignment.employee;
    
    return Container(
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
      child: InkWell(
        onTap: () {
          showModalBottomSheet(
            context: context,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(OptiTheme.radiusXl),
              ),
            ),
            builder: (context) => _ShiftDetailsBottomSheet(
              assignment: assignment,
            ),
          );
        },
        borderRadius: BorderRadius.circular(OptiTheme.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(OptiTheme.spacingMd),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: OptiTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(OptiTheme.radiusMd),
                ),
                child: Center(
                  child: Text(
                    employee.name.split(' ').map((n) => n[0]).take(2).join(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: OptiTheme.spacingXs),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 16,
                          color: OptiTheme.onSurface.withValues(alpha: 0.6),
                        ),
                        const SizedBox(width: OptiTheme.spacingXs),
                        Text(
                          '${timeFormat.format(shift.startTime)} - ${timeFormat.format(shift.endTime)}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: OptiTheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(width: OptiTheme.spacingMd),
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
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: OptiTheme.onSurface.withValues(alpha: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShiftDetailsBottomSheet extends StatelessWidget {
  final ShiftAssignment assignment;
  
  const _ShiftDetailsBottomSheet({
    required this.assignment,
  });
  
  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE, MMMM d');
    final timeFormat = DateFormat('h:mm a');
    final shift = assignment.shift;
    final employee = assignment.employee;
    
    return Container(
      padding: const EdgeInsets.all(OptiTheme.spacingLg),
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
          const SizedBox(height: OptiTheme.spacingLg),
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: OptiTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(OptiTheme.radiusLg),
                ),
                child: Center(
                  child: Text(
                    employee.name.split(' ').map((n) => n[0]).take(2).join(),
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
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      '${employee.role} • ${employee.department}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: OptiTheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: OptiTheme.spacingLg),
          _DetailRow(
            icon: Icons.calendar_today_outlined,
            label: 'Date',
            value: dateFormat.format(shift.startTime),
          ),
          const SizedBox(height: OptiTheme.spacingMd),
          _DetailRow(
            icon: Icons.access_time,
            label: 'Time',
            value: '${timeFormat.format(shift.startTime)} - ${timeFormat.format(shift.endTime)}',
          ),
          const SizedBox(height: OptiTheme.spacingMd),
          _DetailRow(
            icon: Icons.timelapse,
            label: 'Duration',
            value: '${shift.duration.inHours} hours',
          ),
          const SizedBox(height: OptiTheme.spacingMd),
          _DetailRow(
            icon: Icons.location_on_outlined,
            label: 'Location',
            value: shift.location,
          ),
          if (shift.notes.isNotEmpty) ...[
            const SizedBox(height: OptiTheme.spacingMd),
            _DetailRow(
              icon: Icons.note_outlined,
              label: 'Notes',
              value: shift.notes,
            ),
          ],
          const SizedBox(height: OptiTheme.spacingLg),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: OptiTheme.onSurface.withValues(alpha: 0.6),
        ),
        const SizedBox(width: OptiTheme.spacingSm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: OptiTheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}