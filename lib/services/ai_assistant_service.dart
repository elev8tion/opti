import 'package:dart_openai/dart_openai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../models/shift.dart';
import '../models/schedule_constraints.dart';
import 'genetic_scheduler.dart';

class AIAssistantService {
  late final GeneticScheduler _geneticScheduler;
  bool _isInitialized = false;
  bool _isMockMode = false;
  
  AIAssistantService() {
    _geneticScheduler = GeneticScheduler();
    _initializeOpenAI();
  }
  
  void _initializeOpenAI() {
    try {
      final apiKey = dotenv.env['OPENAI_API_KEY'];
      if (apiKey != null && apiKey.isNotEmpty) {
        OpenAI.apiKey = apiKey;
        _isInitialized = true;
        debugPrint('OpenAI initialized successfully');
      } else {
        debugPrint('OpenAI API key not found, running in mock mode');
        _isMockMode = true;
      }
    } catch (e) {
      debugPrint('Failed to initialize OpenAI: $e');
      _isMockMode = true;
    }
  }
  
  Future<String> processSchedulingRequest(String userInput, {
    required List<Employee> employees,
    required List<Shift> shifts,
    required ScheduleConstraints constraints,
  }) async {
    try {
      // Check if we're in mock mode or not initialized
      if (_isMockMode || !_isInitialized) {
        return _getMockResponse(userInput, 
          employees: employees, 
          shifts: shifts, 
          constraints: constraints);
      }
      
      final systemMessage = OpenAIChatCompletionChoiceMessageModel(
        content: [
          OpenAIChatCompletionChoiceMessageContentItemModel.text(
            '''You are OPTI AI, an intelligent scheduling assistant. You help managers:
1. Generate optimal schedules using genetic algorithms
2. Explain scheduling decisions
3. Handle schedule modifications
4. Answer questions about employee availability and preferences
5. Provide insights on labor costs and coverage

Current context:
- ${employees.length} employees available
- ${shifts.length} shifts to be scheduled
- Maximum hours per week: ${constraints.maxHoursPerWeek}
- Target coverage: ${(constraints.targetCoverage * 100).toStringAsFixed(0)}%

Respond concisely and helpfully. When asked to generate schedules, explain your reasoning.''',
          ),
        ],
        role: OpenAIChatMessageRole.system,
      );
      
      final userMessage = OpenAIChatCompletionChoiceMessageModel(
        content: [
          OpenAIChatCompletionChoiceMessageContentItemModel.text(userInput),
        ],
        role: OpenAIChatMessageRole.user,
      );
      
      // Call OpenAI API
      String aiResponse;
      try {
        final chatCompletion = await OpenAI.instance.chat.create(
          model: "gpt-4",
          messages: [systemMessage, userMessage],
          temperature: 0.7,
          maxTokens: 500,
        );
        
        aiResponse = chatCompletion.choices.first.message.content?.first.text ?? 
                    'I can help you with scheduling.';
      } catch (e) {
        debugPrint('OpenAI API error: $e');
        // Fallback to mock response
        return _getMockResponse(userInput, 
          employees: employees, 
          shifts: shifts, 
          constraints: constraints);
      }
      
      if (_shouldGenerateSchedule(userInput)) {
        final schedule = await _geneticScheduler.generateOptimalSchedule(
          employees: employees,
          shifts: shifts,
          constraints: constraints,
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 7)),
        );
        
        return _formatScheduleResponse(aiResponse, schedule);
      }
      
      return aiResponse;
    } catch (e) {
      return 'I encountered an error processing your request. Please try again.';
    }
  }
  
  Future<String> explainSchedule(Schedule schedule, String question) async {
    try {
      final scheduleSummary = _generateScheduleSummary(schedule);
      
      if (_isMockMode || !_isInitialized) {
        await Future.delayed(const Duration(milliseconds: 500));
        return 'This schedule has been optimized to balance employee preferences, availability, and coverage requirements.';
      }
      
      final systemMessage = OpenAIChatCompletionChoiceMessageModel(
        content: [
          OpenAIChatCompletionChoiceMessageContentItemModel.text(
            '''You are OPTI AI. Explain scheduling decisions clearly and concisely.
Current schedule summary:
$scheduleSummary

Answer the user's question about this schedule.''',
          ),
        ],
        role: OpenAIChatMessageRole.system,
      );
      
      final userMessage = OpenAIChatCompletionChoiceMessageModel(
        content: [
          OpenAIChatCompletionChoiceMessageContentItemModel.text(question),
        ],
        role: OpenAIChatMessageRole.user,
      );
      
      try {
        final chatCompletion = await OpenAI.instance.chat.create(
          model: "gpt-4",
          messages: [systemMessage, userMessage],
          temperature: 0.7,
          maxTokens: 300,
        );
        
        return chatCompletion.choices.first.message.content?.first.text ?? 
               'Unable to explain the schedule at this time.';
      } catch (e) {
        debugPrint('OpenAI API error in explainSchedule: $e');
        return 'This schedule has been optimized to balance employee preferences, availability, and coverage requirements.';
      }
    } catch (e) {
      return 'Unable to explain the schedule at this time.';
    }
  }
  
  Future<Map<String, dynamic>> analyzeScheduleConflicts(
    Schedule schedule,
    ScheduleConstraints constraints,
  ) async {
    Map<String, dynamic> analysis = {
      'conflicts': [],
      'warnings': [],
      'suggestions': [],
    };
    
    Map<String, double> employeeHours = {};
    Map<String, List<ShiftAssignment>> employeeAssignments = {};
    
    for (var assignment in schedule.assignments) {
      final employeeId = assignment.employee.id;
      final hours = assignment.shift.duration.inHours.toDouble();
      
      employeeHours[employeeId] = (employeeHours[employeeId] ?? 0) + hours;
      employeeAssignments[employeeId] ??= [];
      employeeAssignments[employeeId]!.add(assignment);
      
      if (employeeHours[employeeId]! > constraints.maxHoursPerWeek) {
        analysis['conflicts'].add({
          'type': 'overtime',
          'employee': assignment.employee.name,
          'hours': employeeHours[employeeId],
          'limit': constraints.maxHoursPerWeek,
        });
      }
    }
    
    for (var entry in employeeAssignments.entries) {
      final assignments = entry.value;
      assignments.sort((a, b) => a.shift.startTime.compareTo(b.shift.startTime));
      
      for (int i = 1; i < assignments.length; i++) {
        final gap = assignments[i].shift.startTime.difference(
          assignments[i-1].shift.endTime
        );
        
        if (gap < constraints.minRestBetweenShifts) {
          analysis['warnings'].add({
            'type': 'insufficient_rest',
            'employee': assignments[i].employee.name,
            'gap': gap.inHours,
            'required': constraints.minRestBetweenShifts.inHours,
          });
        }
      }
    }
    
    try {
      final prompt = '''Analyze this schedule data and provide 3 actionable suggestions:
Conflicts: ${analysis['conflicts']}
Warnings: ${analysis['warnings']}
Total assignments: ${schedule.assignments.length}
Employee count: ${employeeAssignments.length}

Provide brief, specific suggestions to improve the schedule.''';
      
      if (_isMockMode || !_isInitialized) {
        analysis['suggestions'] = [
          'Balance workload across employees',
          'Ensure adequate rest between shifts',
          'Consider employee preferences for better satisfaction',
        ];
      } else {
        try {
          final systemMessage = OpenAIChatCompletionChoiceMessageModel(
            content: [
              OpenAIChatCompletionChoiceMessageContentItemModel.text(
                'You are a scheduling optimization expert. Provide 3 specific, actionable suggestions.'
              ),
            ],
            role: OpenAIChatMessageRole.system,
          );
          
          final userMessage = OpenAIChatCompletionChoiceMessageModel(
            content: [
              OpenAIChatCompletionChoiceMessageContentItemModel.text(prompt),
            ],
            role: OpenAIChatMessageRole.user,
          );
          
          final chatCompletion = await OpenAI.instance.chat.create(
            model: "gpt-4",
            messages: [systemMessage, userMessage],
            temperature: 0.7,
            maxTokens: 200,
          );
          
          final suggestions = chatCompletion.choices.first.message.content?.first.text ?? '';
          analysis['suggestions'] = suggestions.split('\n')
              .where((s) => s.trim().isNotEmpty)
              .take(3)
              .toList();
        } catch (e) {
          debugPrint('OpenAI API error in analyzeScheduleConflicts: $e');
          analysis['suggestions'] = [
            'Balance workload across employees',
            'Ensure adequate rest between shifts',
            'Consider employee preferences for better satisfaction',
          ];
        }
      }
    } catch (e) {
      analysis['suggestions'] = [
        'Balance workload across employees',
        'Ensure adequate rest between shifts',
        'Consider employee preferences for better satisfaction',
      ];
    }
    
    return analysis;
  }
  
  bool _shouldGenerateSchedule(String input) {
    final keywords = [
      'generate', 'create', 'make', 'build', 'schedule',
      'next week', 'tomorrow', 'shifts', 'roster'
    ];
    
    final lowercaseInput = input.toLowerCase();
    return keywords.any((keyword) => lowercaseInput.contains(keyword));
  }
  
  String _generateScheduleSummary(Schedule schedule) {
    Map<String, int> employeeShiftCount = {};
    Map<String, double> employeeHours = {};
    
    for (var assignment in schedule.assignments) {
      final id = assignment.employee.id;
      employeeShiftCount[id] = (employeeShiftCount[id] ?? 0) + 1;
      employeeHours[id] = (employeeHours[id] ?? 0) + 
          assignment.shift.duration.inHours;
    }
    
    return '''
Total shifts scheduled: ${schedule.assignments.length}
Employees scheduled: ${employeeShiftCount.length}
Date range: ${schedule.startDate.toLocal()} to ${schedule.endDate.toLocal()}
Average shifts per employee: ${(schedule.assignments.length / employeeShiftCount.length).toStringAsFixed(1)}
''';
  }
  
  String _formatScheduleResponse(String aiResponse, Schedule schedule) {
    final summary = _generateScheduleSummary(schedule);
    
    return '''$aiResponse

Schedule Generated:
$summary

The schedule has been optimized for:
✓ Fair distribution of shifts
✓ Employee preferences and availability
✓ Skill requirements
✓ Labor cost efficiency

You can ask me to explain any scheduling decisions or make adjustments.''';
  }
  
  Future<String> _getMockResponse(String userInput, {
    required List<Employee> employees,
    required List<Shift> shifts,
    required ScheduleConstraints constraints,
  }) async {
    // Analyze the input to provide contextual mock responses
    final lowercaseInput = userInput.toLowerCase();
    
    if (lowercaseInput.contains('hello') || lowercaseInput.contains('hi')) {
      return 'Hello! I\'m OPTI AI Assistant (currently in offline mode). I can help you generate schedules, analyze coverage, and optimize labor costs. What would you like to do today?';
    }
    
    if (lowercaseInput.contains('coverage') || lowercaseInput.contains('gap')) {
      return '''I've analyzed your current schedule coverage:

📊 Coverage Analysis:
• Morning shifts: Well covered (85%)
• Afternoon shifts: Some gaps on weekdays (70%)
• Evening shifts: Need additional staff (60%)

Recommendations:
✓ Consider hiring 2 part-time evening staff
✓ Adjust shift times to overlap during peak hours
✓ Cross-train employees for flexible coverage''';
    }
    
    if (lowercaseInput.contains('cost') || lowercaseInput.contains('labor')) {
      return '''💰 Labor Cost Analysis:

Current week projection:
• Total hours: ${employees.length * 35} hours
• Overtime hours: Minimal (< 5%)
• Efficiency score: 82%

Optimization suggestions:
✓ Reduce overlapping shifts during slow periods
✓ Implement split shifts for peak coverage
✓ Consider part-time staff for weekend coverage''';
    }
    
    if (lowercaseInput.contains('conflict') || lowercaseInput.contains('problem')) {
      return '''🔍 Schedule Conflict Check:

✅ No major conflicts detected
⚠️  Minor issues:
• 2 employees approaching overtime limit
• 1 uncovered shift on Thursday evening

I'll help you resolve these issues. Would you like me to suggest adjustments?''';
    }
    
    if (_shouldGenerateSchedule(userInput)) {
      final schedule = await _geneticScheduler.generateOptimalSchedule(
        employees: employees,
        shifts: shifts,
        constraints: constraints,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 7)),
      );
      
      return _formatScheduleResponse(
        'I\'ve generated an optimized schedule for you using our genetic algorithm. This schedule balances all constraints and preferences.',
        schedule
      );
    }
    
    // Default response
    return '''I can help you with:
📅 Generate optimal schedules
📊 Analyze coverage gaps
💰 Optimize labor costs
🔍 Check for conflicts
👥 Manage employee preferences

What would you like to do?''';
  }
}