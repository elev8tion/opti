import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'shift.g.dart';

@JsonSerializable()
class Shift extends Equatable {
  final String id;
  final String name;
  final DateTime startTime;
  final DateTime endTime;
  final String type;
  final List<String> requiredSkills;
  final int requiredStaff;
  final String location;
  final String department;
  final bool isOvertime;
  final String notes;
  final double bonusRate;
  
  const Shift({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.type,
    this.requiredSkills = const [],
    this.requiredStaff = 1,
    required this.location,
    required this.department,
    this.isOvertime = false,
    this.notes = '',
    this.bonusRate = 1.0,
  });
  
  Duration get duration => endTime.difference(startTime);
  
  factory Shift.fromJson(Map<String, dynamic> json) => 
      _$ShiftFromJson(json);
  
  Map<String, dynamic> toJson() => _$ShiftToJson(this);
  
  @override
  List<Object?> get props => [
    id, name, startTime, endTime, type, requiredSkills,
    requiredStaff, location, department, isOvertime, notes, bonusRate
  ];
  
  Shift copyWith({
    String? id,
    String? name,
    DateTime? startTime,
    DateTime? endTime,
    String? type,
    List<String>? requiredSkills,
    int? requiredStaff,
    String? location,
    String? department,
    bool? isOvertime,
    String? notes,
    double? bonusRate,
  }) {
    return Shift(
      id: id ?? this.id,
      name: name ?? this.name,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      type: type ?? this.type,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      requiredStaff: requiredStaff ?? this.requiredStaff,
      location: location ?? this.location,
      department: department ?? this.department,
      isOvertime: isOvertime ?? this.isOvertime,
      notes: notes ?? this.notes,
      bonusRate: bonusRate ?? this.bonusRate,
    );
  }
  
  bool overlaps(Shift other) {
    return startTime.isBefore(other.endTime) && endTime.isAfter(other.startTime);
  }
  
  bool canBeAssignedTo(List<String> employeeSkills) {
    if (requiredSkills.isEmpty) return true;
    return requiredSkills.every((skill) => employeeSkills.contains(skill));
  }
}