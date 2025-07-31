// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_constraints.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ScheduleConstraints _$ScheduleConstraintsFromJson(Map<String, dynamic> json) =>
    ScheduleConstraints(
      maxHoursPerWeek: (json['maxHoursPerWeek'] as num?)?.toDouble() ?? 40,
      maxHoursPerDay: (json['maxHoursPerDay'] as num?)?.toDouble() ?? 10,
      maxShiftsPerDay: (json['maxShiftsPerDay'] as num?)?.toInt() ?? 2,
      maxConsecutiveDays: (json['maxConsecutiveDays'] as num?)?.toInt() ?? 6,
      minRestBetweenShifts: json['minRestBetweenShifts'] == null
          ? const Duration(hours: 8)
          : Duration(
              microseconds: (json['minRestBetweenShifts'] as num).toInt()),
      requiredShifts: (json['requiredShifts'] as num?)?.toInt() ?? 0,
      maxOvertimeHours: (json['maxOvertimeHours'] as num?)?.toDouble() ?? 10,
      allowDoubleShifts: json['allowDoubleShifts'] as bool? ?? false,
      requireSkillMatch: json['requireSkillMatch'] as bool? ?? true,
      targetCoverage: (json['targetCoverage'] as num?)?.toDouble() ?? 1.0,
      maxLaborCost:
          (json['maxLaborCost'] as num?)?.toDouble() ?? double.infinity,
      minStaffByDepartment:
          (json['minStaffByDepartment'] as Map<String, dynamic>?)?.map(
                (k, e) => MapEntry(k, (e as num).toInt()),
              ) ??
              const {},
      minStaffByShift: (json['minStaffByShift'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const {},
    );

Map<String, dynamic> _$ScheduleConstraintsToJson(
        ScheduleConstraints instance) =>
    <String, dynamic>{
      'maxHoursPerWeek': instance.maxHoursPerWeek,
      'maxHoursPerDay': instance.maxHoursPerDay,
      'maxShiftsPerDay': instance.maxShiftsPerDay,
      'maxConsecutiveDays': instance.maxConsecutiveDays,
      'minRestBetweenShifts': instance.minRestBetweenShifts.inMicroseconds,
      'requiredShifts': instance.requiredShifts,
      'maxOvertimeHours': instance.maxOvertimeHours,
      'allowDoubleShifts': instance.allowDoubleShifts,
      'requireSkillMatch': instance.requireSkillMatch,
      'targetCoverage': instance.targetCoverage,
      'maxLaborCost': instance.maxLaborCost,
      'minStaffByDepartment': instance.minStaffByDepartment,
      'minStaffByShift': instance.minStaffByShift,
    };
