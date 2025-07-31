import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'employee.g.dart';

@JsonSerializable()
class Employee extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String profileImageUrl;
  final double hourlyRate;
  final List<String> skills;
  final List<String> preferredShifts;
  final List<DateRange> unavailableDates;
  final int maxHoursPerWeek;
  final String role;
  final String department;
  final DateTime joinDate;
  final bool isActive;
  
  const Employee({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.profileImageUrl = '',
    required this.hourlyRate,
    this.skills = const [],
    this.preferredShifts = const [],
    this.unavailableDates = const [],
    this.maxHoursPerWeek = 40,
    required this.role,
    required this.department,
    required this.joinDate,
    this.isActive = true,
  });
  
  factory Employee.fromJson(Map<String, dynamic> json) => 
      _$EmployeeFromJson(json);
  
  Map<String, dynamic> toJson() => _$EmployeeToJson(this);
  
  @override
  List<Object?> get props => [
    id, name, email, phone, profileImageUrl, hourlyRate,
    skills, preferredShifts, unavailableDates, maxHoursPerWeek,
    role, department, joinDate, isActive
  ];
  
  Employee copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? profileImageUrl,
    double? hourlyRate,
    List<String>? skills,
    List<String>? preferredShifts,
    List<DateRange>? unavailableDates,
    int? maxHoursPerWeek,
    String? role,
    String? department,
    DateTime? joinDate,
    bool? isActive,
  }) {
    return Employee(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      skills: skills ?? this.skills,
      preferredShifts: preferredShifts ?? this.preferredShifts,
      unavailableDates: unavailableDates ?? this.unavailableDates,
      maxHoursPerWeek: maxHoursPerWeek ?? this.maxHoursPerWeek,
      role: role ?? this.role,
      department: department ?? this.department,
      joinDate: joinDate ?? this.joinDate,
      isActive: isActive ?? this.isActive,
    );
  }
}

@JsonSerializable()
class DateRange extends Equatable {
  final DateTime start;
  final DateTime end;
  final String reason;
  
  const DateRange({
    required this.start,
    required this.end,
    this.reason = '',
  });
  
  factory DateRange.fromJson(Map<String, dynamic> json) => 
      _$DateRangeFromJson(json);
  
  Map<String, dynamic> toJson() => _$DateRangeToJson(this);
  
  @override
  List<Object?> get props => [start, end, reason];
  
  bool contains(DateTime date) {
    return date.isAfter(start) && date.isBefore(end);
  }
  
  bool overlaps(DateRange other) {
    return start.isBefore(other.end) && end.isAfter(other.start);
  }
}