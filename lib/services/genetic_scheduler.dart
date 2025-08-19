import 'dart:math';
import 'package:equatable/equatable.dart';
import '../models/shift.dart';
import '../models/employee.dart';
import '../models/schedule_constraints.dart';

class GeneticScheduler {
  final Random _random = Random();
  
  final double crossoverRate = 0.8;
  final double mutationRate = 0.1;
  final int populationSize = 100;
  final int maxGenerations = 50;
  final int tournamentSize = 5;
  
  Future<Schedule> generateOptimalSchedule({
    required List<Employee> employees,
    required List<Shift> shifts,
    required ScheduleConstraints constraints,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    // Guard against empty data
    if (employees.isEmpty || shifts.isEmpty) {
      return Schedule(
        startDate: startDate,
        endDate: endDate,
        assignments: const [],
      );
    }
    
    List<Schedule> population = _initializePopulation(
      employees, shifts, constraints, startDate, endDate
    );
    
    // Guard against empty population
    if (population.isEmpty) {
      return Schedule(
        startDate: startDate,
        endDate: endDate,
        assignments: const [],
      );
    }
    
    Schedule bestSchedule = population.first;
    double bestFitness = _calculateFitness(bestSchedule, constraints);
    
    for (int generation = 0; generation < maxGenerations; generation++) {
      List<Schedule> newPopulation = [];
      
      while (newPopulation.length < populationSize) {
        Schedule parent1 = _tournamentSelection(population, constraints);
        Schedule parent2 = _tournamentSelection(population, constraints);
        
        List<Schedule> offspring = _random.nextDouble() < crossoverRate
            ? _crossover(parent1, parent2)
            : [parent1, parent2];
        
        for (Schedule child in offspring) {
          if (_random.nextDouble() < mutationRate) {
            child = _mutate(child, employees, shifts);
          }
          
          if (_isValid(child, constraints)) {
            newPopulation.add(child);
          }
        }
      }
      
      population = newPopulation;
      
      for (Schedule schedule in population) {
        double fitness = _calculateFitness(schedule, constraints);
        if (fitness > bestFitness) {
          bestFitness = fitness;
          bestSchedule = schedule;
        }
      }
    }
    
    return bestSchedule;
  }
  
  List<Schedule> _initializePopulation(
    List<Employee> employees,
    List<Shift> shifts,
    ScheduleConstraints constraints,
    DateTime startDate,
    DateTime endDate,
  ) {
    List<Schedule> population = [];
    
    for (int i = 0; i < populationSize; i++) {
      Schedule schedule = Schedule(
        startDate: startDate,
        endDate: endDate,
        assignments: const [],
      );
      
      for (Shift shift in shifts) {
        List<Employee> availableEmployees = employees.where((e) =>
          _isEmployeeAvailable(e, shift, constraints)
        ).toList();
        
        if (availableEmployees.isNotEmpty) {
          Employee selectedEmployee = availableEmployees[
            _random.nextInt(availableEmployees.length)
          ];
          
          final updatedAssignments = List<ShiftAssignment>.from(schedule.assignments)
            ..add(ShiftAssignment(
              shift: shift,
              employee: selectedEmployee,
            ));
          
          schedule = Schedule(
            startDate: schedule.startDate,
            endDate: schedule.endDate,
            assignments: updatedAssignments,
          );
        }
      }
      
      population.add(schedule);
    }
    
    return population;
  }
  
  double _calculateFitness(Schedule schedule, ScheduleConstraints constraints) {
    double fitness = 0.0;
    
    double coverage = _calculateCoverage(schedule, constraints);
    fitness += coverage * 0.3;
    
    double fairness = _calculateFairness(schedule);
    fitness += fairness * 0.25;
    
    double cost = _calculateCost(schedule);
    fitness += (1.0 - cost) * 0.2;
    
    double preferenceMatch = _calculatePreferenceMatch(schedule);
    fitness += preferenceMatch * 0.25;
    
    return fitness;
  }
  
  double _calculateCoverage(Schedule schedule, ScheduleConstraints constraints) {
    int totalShifts = constraints.requiredShifts;
    int coveredShifts = schedule.assignments.length;
    return min(1.0, coveredShifts / totalShifts);
  }
  
  double _calculateFairness(Schedule schedule) {
    if (schedule.assignments.isEmpty) return 0.0;
    
    Map<String, int> employeeHours = {};
    for (var assignment in schedule.assignments) {
      employeeHours[assignment.employee.id] = 
          (employeeHours[assignment.employee.id] ?? 0) + 
          assignment.shift.duration.inHours;
    }
    
    if (employeeHours.isEmpty) return 0.0;
    
    double mean = employeeHours.values.reduce((a, b) => a + b) / 
                  employeeHours.length;
    double variance = employeeHours.values
        .map((hours) => pow(hours - mean, 2))
        .reduce((a, b) => a + b) / employeeHours.length;
    double stdDev = sqrt(variance);
    
    return 1.0 / (1.0 + stdDev / mean);
  }
  
  double _calculateCost(Schedule schedule) {
    double totalCost = 0.0;
    double maxCost = 0.0;
    
    for (var assignment in schedule.assignments) {
      double shiftCost = assignment.employee.hourlyRate * 
                        assignment.shift.duration.inHours;
      
      if (assignment.shift.isOvertime) {
        shiftCost *= 1.5;
      }
      
      totalCost += shiftCost;
      maxCost += assignment.shift.duration.inHours * 50.0;
    }
    
    return totalCost / maxCost;
  }
  
  double _calculatePreferenceMatch(Schedule schedule) {
    if (schedule.assignments.isEmpty) return 0.0;
    
    int matches = 0;
    for (var assignment in schedule.assignments) {
      if (assignment.employee.preferredShifts.contains(assignment.shift.type)) {
        matches++;
      }
    }
    
    return matches / schedule.assignments.length;
  }
  
  Schedule _tournamentSelection(
    List<Schedule> population, 
    ScheduleConstraints constraints
  ) {
    List<Schedule> tournament = [];
    
    for (int i = 0; i < tournamentSize; i++) {
      tournament.add(population[_random.nextInt(population.length)]);
    }
    
    tournament.sort((a, b) => 
      _calculateFitness(b, constraints)
          .compareTo(_calculateFitness(a, constraints))
    );
    
    return tournament.first;
  }
  
  List<Schedule> _crossover(Schedule parent1, Schedule parent2) {
    int crossoverPoint = _random.nextInt(
      min(parent1.assignments.length, parent2.assignments.length)
    );
    
    Schedule child1 = Schedule(
      startDate: parent1.startDate,
      endDate: parent1.endDate,
      assignments: [
        ...parent1.assignments.take(crossoverPoint),
        ...parent2.assignments.skip(crossoverPoint),
      ],
    );
    
    Schedule child2 = Schedule(
      startDate: parent2.startDate,
      endDate: parent2.endDate,
      assignments: [
        ...parent2.assignments.take(crossoverPoint),
        ...parent1.assignments.skip(crossoverPoint),
      ],
    );
    
    return [child1, child2];
  }
  
  Schedule _mutate(Schedule schedule, List<Employee> employees, List<Shift> shifts) {
    List<ShiftAssignment> mutatedAssignments = List.from(schedule.assignments);
    
    if (mutatedAssignments.isNotEmpty && _random.nextDouble() < 0.5) {
      int index = _random.nextInt(mutatedAssignments.length);
      ShiftAssignment assignment = mutatedAssignments[index];
      
      List<Employee> alternatives = employees.where((e) => 
        e.id != assignment.employee.id
      ).toList();
      
      if (alternatives.isNotEmpty) {
        mutatedAssignments[index] = ShiftAssignment(
          shift: assignment.shift,
          employee: alternatives[_random.nextInt(alternatives.length)],
        );
      }
    }
    
    if (_random.nextDouble() < 0.3 && mutatedAssignments.length > 1) {
      int i = _random.nextInt(mutatedAssignments.length);
      int j = _random.nextInt(mutatedAssignments.length);
      
      ShiftAssignment temp = mutatedAssignments[i];
      mutatedAssignments[i] = mutatedAssignments[j];
      mutatedAssignments[j] = temp;
    }
    
    return Schedule(
      startDate: schedule.startDate,
      endDate: schedule.endDate,
      assignments: mutatedAssignments,
    );
  }
  
  bool _isValid(Schedule schedule, ScheduleConstraints constraints) {
    Map<String, double> employeeHours = {};
    
    for (var assignment in schedule.assignments) {
      String employeeId = assignment.employee.id;
      double hours = assignment.shift.duration.inHours.toDouble();
      
      employeeHours[employeeId] = (employeeHours[employeeId] ?? 0) + hours;
      
      if (employeeHours[employeeId]! > constraints.maxHoursPerWeek) {
        return false;
      }
    }
    
    Map<DateTime, List<ShiftAssignment>> dailyAssignments = {};
    for (var assignment in schedule.assignments) {
      DateTime date = DateTime(
        assignment.shift.startTime.year,
        assignment.shift.startTime.month,
        assignment.shift.startTime.day,
      );
      
      dailyAssignments[date] ??= [];
      dailyAssignments[date]!.add(assignment);
    }
    
    for (var assignments in dailyAssignments.values) {
      Map<String, List<ShiftAssignment>> employeeShifts = {};
      
      for (var assignment in assignments) {
        employeeShifts[assignment.employee.id] ??= [];
        employeeShifts[assignment.employee.id]!.add(assignment);
      }
      
      for (var shifts in employeeShifts.values) {
        if (shifts.length > constraints.maxShiftsPerDay) {
          return false;
        }
        
        shifts.sort((a, b) => a.shift.startTime.compareTo(b.shift.startTime));
        
        for (int i = 1; i < shifts.length; i++) {
          Duration gap = shifts[i].shift.startTime.difference(
            shifts[i-1].shift.endTime
          );
          
          if (gap < constraints.minRestBetweenShifts) {
            return false;
          }
        }
      }
    }
    
    return true;
  }
  
  bool _isEmployeeAvailable(
    Employee employee, 
    Shift shift, 
    ScheduleConstraints constraints
  ) {
    for (var unavailable in employee.unavailableDates) {
      if (shift.startTime.isAfter(unavailable.start) && 
          shift.startTime.isBefore(unavailable.end)) {
        return false;
      }
    }
    
    if (!employee.skills.any((skill) => shift.requiredSkills.contains(skill))) {
      return false;
    }
    
    return true;
  }
}

class Schedule extends Equatable {
  final DateTime startDate;
  final DateTime endDate;
  final List<ShiftAssignment> assignments;
  
  const Schedule({
    required this.startDate,
    required this.endDate,
    required this.assignments,
  });
  
  @override
  List<Object?> get props => [startDate, endDate, assignments];
}

class ShiftAssignment extends Equatable {
  final Shift shift;
  final Employee employee;
  
  const ShiftAssignment({
    required this.shift,
    required this.employee,
  });
  
  @override
  List<Object?> get props => [shift, employee];
}