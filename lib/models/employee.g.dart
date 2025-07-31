// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Employee _$EmployeeFromJson(Map<String, dynamic> json) => Employee(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      profileImageUrl: json['profileImageUrl'] as String? ?? '',
      hourlyRate: (json['hourlyRate'] as num).toDouble(),
      skills: (json['skills'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      preferredShifts: (json['preferredShifts'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      unavailableDates: (json['unavailableDates'] as List<dynamic>?)
              ?.map((e) => DateRange.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      maxHoursPerWeek: (json['maxHoursPerWeek'] as num?)?.toInt() ?? 40,
      role: json['role'] as String,
      department: json['department'] as String,
      joinDate: DateTime.parse(json['joinDate'] as String),
      isActive: json['isActive'] as bool? ?? true,
    );

Map<String, dynamic> _$EmployeeToJson(Employee instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'phone': instance.phone,
      'profileImageUrl': instance.profileImageUrl,
      'hourlyRate': instance.hourlyRate,
      'skills': instance.skills,
      'preferredShifts': instance.preferredShifts,
      'unavailableDates': instance.unavailableDates,
      'maxHoursPerWeek': instance.maxHoursPerWeek,
      'role': instance.role,
      'department': instance.department,
      'joinDate': instance.joinDate.toIso8601String(),
      'isActive': instance.isActive,
    };

DateRange _$DateRangeFromJson(Map<String, dynamic> json) => DateRange(
      start: DateTime.parse(json['start'] as String),
      end: DateTime.parse(json['end'] as String),
      reason: json['reason'] as String? ?? '',
    );

Map<String, dynamic> _$DateRangeToJson(DateRange instance) => <String, dynamic>{
      'start': instance.start.toIso8601String(),
      'end': instance.end.toIso8601String(),
      'reason': instance.reason,
    };
