// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shift.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Shift _$ShiftFromJson(Map<String, dynamic> json) => Shift(
      id: json['id'] as String,
      name: json['name'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      type: json['type'] as String,
      requiredSkills: (json['requiredSkills'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      requiredStaff: (json['requiredStaff'] as num?)?.toInt() ?? 1,
      location: json['location'] as String,
      department: json['department'] as String,
      isOvertime: json['isOvertime'] as bool? ?? false,
      notes: json['notes'] as String? ?? '',
      bonusRate: (json['bonusRate'] as num?)?.toDouble() ?? 1.0,
    );

Map<String, dynamic> _$ShiftToJson(Shift instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'startTime': instance.startTime.toIso8601String(),
      'endTime': instance.endTime.toIso8601String(),
      'type': instance.type,
      'requiredSkills': instance.requiredSkills,
      'requiredStaff': instance.requiredStaff,
      'location': instance.location,
      'department': instance.department,
      'isOvertime': instance.isOvertime,
      'notes': instance.notes,
      'bonusRate': instance.bonusRate,
    };
