import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'schedule_constraints.g.dart';

@JsonSerializable()
class ScheduleConstraints extends Equatable {
  final double maxHoursPerWeek;
  final double maxHoursPerDay;
  final int maxShiftsPerDay;
  final int maxConsecutiveDays;
  final Duration minRestBetweenShifts;
  final int requiredShifts;
  final double maxOvertimeHours;
  final bool allowDoubleShifts;
  final bool requireSkillMatch;
  final double targetCoverage;
  final double maxLaborCost;
  final Map<String, int> minStaffByDepartment;
  final Map<String, int> minStaffByShift;
  
  const ScheduleConstraints({
    this.maxHoursPerWeek = 40,
    this.maxHoursPerDay = 10,
    this.maxShiftsPerDay = 2,
    this.maxConsecutiveDays = 6,
    this.minRestBetweenShifts = const Duration(hours: 8),
    this.requiredShifts = 0,
    this.maxOvertimeHours = 10,
    this.allowDoubleShifts = false,
    this.requireSkillMatch = true,
    this.targetCoverage = 1.0,
    this.maxLaborCost = double.infinity,
    this.minStaffByDepartment = const {},
    this.minStaffByShift = const {},
  });
  
  factory ScheduleConstraints.fromJson(Map<String, dynamic> json) => 
      _$ScheduleConstraintsFromJson(json);
  
  Map<String, dynamic> toJson() => _$ScheduleConstraintsToJson(this);
  
  @override
  List<Object?> get props => [
    maxHoursPerWeek, maxHoursPerDay, maxShiftsPerDay, maxConsecutiveDays,
    minRestBetweenShifts, requiredShifts, maxOvertimeHours, allowDoubleShifts,
    requireSkillMatch, targetCoverage, maxLaborCost, minStaffByDepartment,
    minStaffByShift
  ];
  
  ScheduleConstraints copyWith({
    double? maxHoursPerWeek,
    double? maxHoursPerDay,
    int? maxShiftsPerDay,
    int? maxConsecutiveDays,
    Duration? minRestBetweenShifts,
    int? requiredShifts,
    double? maxOvertimeHours,
    bool? allowDoubleShifts,
    bool? requireSkillMatch,
    double? targetCoverage,
    double? maxLaborCost,
    Map<String, int>? minStaffByDepartment,
    Map<String, int>? minStaffByShift,
  }) {
    return ScheduleConstraints(
      maxHoursPerWeek: maxHoursPerWeek ?? this.maxHoursPerWeek,
      maxHoursPerDay: maxHoursPerDay ?? this.maxHoursPerDay,
      maxShiftsPerDay: maxShiftsPerDay ?? this.maxShiftsPerDay,
      maxConsecutiveDays: maxConsecutiveDays ?? this.maxConsecutiveDays,
      minRestBetweenShifts: minRestBetweenShifts ?? this.minRestBetweenShifts,
      requiredShifts: requiredShifts ?? this.requiredShifts,
      maxOvertimeHours: maxOvertimeHours ?? this.maxOvertimeHours,
      allowDoubleShifts: allowDoubleShifts ?? this.allowDoubleShifts,
      requireSkillMatch: requireSkillMatch ?? this.requireSkillMatch,
      targetCoverage: targetCoverage ?? this.targetCoverage,
      maxLaborCost: maxLaborCost ?? this.maxLaborCost,
      minStaffByDepartment: minStaffByDepartment ?? this.minStaffByDepartment,
      minStaffByShift: minStaffByShift ?? this.minStaffByShift,
    );
  }
  
  bool validateSchedule(Map<String, dynamic> scheduleData) {
    return true;
  }
  
  List<String> getViolations(Map<String, dynamic> scheduleData) {
    List<String> violations = [];
    
    return violations;
  }
}