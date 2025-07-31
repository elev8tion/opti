import 'package:flutter/material.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:uuid/uuid.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:go_router/go_router.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/app_state_provider.dart';
import '../../services/ai_assistant_service.dart';
import '../../core/theme.dart';
import '../../services/genetic_scheduler.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<types.Message> _messages = [];
  final _user = const types.User(id: 'user');
  final _assistant = const types.User(
    id: 'assistant',
    firstName: 'OPTI',
    lastName: 'AI',
  );
  
  late final AIAssistantService _aiService;
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _voiceText = '';
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _aiService = AIAssistantService();
    _speech = stt.SpeechToText();
    _addWelcomeMessage();
    
    // Initialize speech in the background without blocking UI
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initSpeech();
      }
    });
  }

  Future<void> _initSpeech() async {
    try {
      bool available = await _speech.initialize(
        onError: (val) => debugPrint('Speech error: $val'),
        onStatus: (val) => debugPrint('Speech status: $val'),
      );
      if (!available) {
        debugPrint('Speech recognition not available');
      }
    } catch (e) {
      debugPrint('Speech recognition initialization failed: $e');
    }
  }

  void _addWelcomeMessage() {
    final welcomeMessage = types.TextMessage(
      author: _assistant,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: const Uuid().v4(),
      text: 'Hi! I\'m OPTI AI, your intelligent scheduling assistant. I can help you generate schedules, analyze coverage gaps, optimize labor costs, and more. How can I assist you today?',
    );
    setState(() {
      _messages.insert(0, welcomeMessage);
    });
  }


  Future<void> _handleSendPressed(types.PartialText message) async {
    final textMessage = types.TextMessage(
      author: _user,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: const Uuid().v4(),
      text: message.text,
    );

    setState(() {
      _messages.insert(0, textMessage);
      _isTyping = true;
    });

    await _processMessage(message.text);
  }

  Future<void> _processMessage(String text) async {
    final scheduleProvider = Provider.of<ScheduleProvider>(context, listen: false);
    
    try {
      String response = await _aiService.processSchedulingRequest(
        text,
        employees: scheduleProvider.employees,
        shifts: scheduleProvider.availableShifts,
        constraints: scheduleProvider.constraints,
      );

      // Check if a schedule was generated
      if (response.contains('Schedule Generated:')) {
        // Refresh the schedule in the provider
        await scheduleProvider.generateSchedule(
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 7)),
        );
        
        // Add schedule card to the chat
        _addScheduleCard(scheduleProvider.currentSchedule);
      }

      final responseMessage = types.TextMessage(
        author: _assistant,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        id: const Uuid().v4(),
        text: response,
      );

      setState(() {
        _messages.insert(0, responseMessage);
        _isTyping = false;
      });
    } catch (e) {
      final errorMessage = types.TextMessage(
        author: _assistant,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        id: const Uuid().v4(),
        text: 'I apologize, but I encountered an error processing your request. Please try again.',
      );

      setState(() {
        _messages.insert(0, errorMessage);
        _isTyping = false;
      });
    }
  }

  void _addScheduleCard(Schedule? schedule) {
    if (schedule == null) return;

    final customMessage = types.CustomMessage(
      author: _assistant,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: const Uuid().v4(),
      metadata: {
        'type': 'schedule_card',
        'schedule': schedule,
      },
    );

    setState(() {
      _messages.insert(0, customMessage);
    });
  }

  Future<void> _handleQuickAction(String action) async {
    final textMessage = types.TextMessage(
      author: _user,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: const Uuid().v4(),
      text: action,
    );

    setState(() {
      _messages.insert(0, textMessage);
      _isTyping = true;
    });

    await _processMessage(action);
  }

  Future<void> _startListening() async {
    try {
      final permission = await Permission.microphone.request();
      if (!permission.isGranted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Microphone permission is required for voice input'),
            ),
          );
        }
        return;
      }

      if (!_isListening) {
        bool available = await _speech.initialize();
        if (available) {
          setState(() => _isListening = true);
          _speech.listen(
            onResult: (result) {
              if (mounted) {
                setState(() {
                  _voiceText = result.recognizedWords;
                });
              }
            },
          );
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Speech recognition is not available on this device'),
              ),
            );
          }
        }
      } else {
        setState(() => _isListening = false);
        _speech.stop();
        
        if (_voiceText.isNotEmpty) {
          final textMessage = types.PartialText(text: _voiceText);
          _handleSendPressed(textMessage);
          _voiceText = '';
        }
      }
    } catch (e) {
      debugPrint('Error in voice input: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Voice input is not available on this device'),
          ),
        );
      }
    }
  }

  Widget _buildQuickActions() {
    final actions = [
      'Generate next week\'s schedule',
      'Show coverage gaps',
      'Optimize labor costs',
      'Check conflicts',
    ];

    return Container(
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: OptiTheme.spacingMd),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (context, index) => const SizedBox(width: OptiTheme.spacingSm),
        itemBuilder: (context, index) {
          return ActionChip(
            label: Text(actions[index]),
            onPressed: () => _handleQuickAction(actions[index]),
            backgroundColor: OptiTheme.primary.withOpacity(0.1),
            labelStyle: const TextStyle(
              color: OptiTheme.primary,
              fontWeight: FontWeight.w500,
            ),
            side: const BorderSide(
              color: OptiTheme.primary,
              width: 1.5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
            ),
          );
        },
      ),
    );
  }

  Widget _buildScheduleCard(Schedule schedule) {
    return Container(
      margin: const EdgeInsets.all(OptiTheme.spacingMd),
      padding: const EdgeInsets.all(OptiTheme.spacingMd),
      decoration: BoxDecoration(
        color: OptiTheme.surface,
        borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
        border: Border.all(
          color: OptiTheme.onSurface.withOpacity(0.1),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(OptiTheme.spacingSm),
                decoration: BoxDecoration(
                  color: OptiTheme.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.calendar_month,
                  color: OptiTheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: OptiTheme.spacingSm),
              Text(
                'Generated Schedule',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: OptiTheme.spacingMd),
          _buildScheduleInfo('Period', 
            '${_formatDate(schedule.startDate)} - ${_formatDate(schedule.endDate)}'),
          const SizedBox(height: OptiTheme.spacingSm),
          _buildScheduleInfo('Total Shifts', '${schedule.assignments.length}'),
          const SizedBox(height: OptiTheme.spacingSm),
          _buildScheduleInfo('Employees Scheduled', 
            '${schedule.assignments.map((a) => a.employee.id).toSet().length}'),
          const SizedBox(height: OptiTheme.spacingMd),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/schedule-details');
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(
                  color: OptiTheme.primary,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
                ),
              ),
              child: const Text('View Full Schedule'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleInfo(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: OptiTheme.onSurface.withOpacity(0.6),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}';
  }

  Widget _customMessageBuilder(types.CustomMessage message, {required int messageWidth}) {
    if (message.metadata?['type'] == 'schedule_card') {
      final schedule = message.metadata?['schedule'] as Schedule?;
      if (schedule != null) {
        return _buildScheduleCard(schedule);
      }
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OptiTheme.background,
      appBar: AppBar(
        title: const Text('AI Assistant'),
        backgroundColor: OptiTheme.surface,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () {
            context.read<AppStateProvider>().setNavigationIndex(0);
            context.go('/');
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: OptiTheme.spacingMd),
            _buildQuickActions(),
            const SizedBox(height: OptiTheme.spacingMd),
            Expanded(
              child: Chat(
                messages: _messages,
                onSendPressed: _handleSendPressed,
                user: _user,
                showUserAvatars: true,
                showUserNames: true,
                theme: DefaultChatTheme(
                  backgroundColor: OptiTheme.background,
                  primaryColor: OptiTheme.primary,
                  secondaryColor: OptiTheme.primary.withOpacity(0.1),
                  inputBackgroundColor: OptiTheme.surface,
                  inputBorderRadius: BorderRadius.circular(OptiTheme.radiusXl),
                  inputContainerDecoration: BoxDecoration(
                    color: OptiTheme.surface,
                    borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
                    border: Border.all(
                      color: OptiTheme.onSurface.withOpacity(0.1),
                      width: 1.5,
                    ),
                  ),
                  inputTextColor: OptiTheme.onSurface,
                  inputTextStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Inter',
                  ),
                  messageBorderRadius: 20,
                  messageInsetsHorizontal: OptiTheme.spacingMd,
                  messageInsetsVertical: OptiTheme.spacingSm,
                  receivedMessageBodyTextStyle: const TextStyle(
                    color: OptiTheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Inter',
                  ),
                  sentMessageBodyTextStyle: const TextStyle(
                    color: OptiTheme.onPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Inter',
                  ),
                  userAvatarNameColors: const [OptiTheme.primary],
                  userAvatarTextStyle: const TextStyle(
                    color: OptiTheme.onPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Inter',
                  ),
                  userNameTextStyle: const TextStyle(
                    color: OptiTheme.onSurface,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Inter',
                  ),
                  typingIndicatorTheme: const TypingIndicatorTheme(
                    animatedCirclesColor: OptiTheme.primary,
                    animatedCircleSize: 8.0,
                    bubbleColor: OptiTheme.surface,
                    bubbleBorder: BorderRadius.all(Radius.circular(27.0)),
                    countAvatarColor: OptiTheme.primary,
                    countTextColor: OptiTheme.onPrimary,
                    multipleUserTextStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: OptiTheme.onSurface,
                    ),
                  ),
                ),
                customMessageBuilder: _customMessageBuilder,
                typingIndicatorOptions: TypingIndicatorOptions(
                  typingUsers: _isTyping ? [_assistant] : [],
                ),
                customBottomWidget: Container(
                  padding: const EdgeInsets.all(OptiTheme.spacingMd),
                  decoration: BoxDecoration(
                    color: OptiTheme.surface,
                    border: Border(
                      top: BorderSide(
                        color: OptiTheme.onSurface.withOpacity(0.1),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: OptiTheme.background,
                            borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
                            border: Border.all(
                              color: OptiTheme.onSurface.withOpacity(0.1),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  decoration: InputDecoration(
                                    hintText: _isListening 
                                        ? 'Listening...' 
                                        : 'Type a message...',
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: OptiTheme.spacingMd,
                                      vertical: OptiTheme.spacingSm,
                                    ),
                                  ),
                                  onSubmitted: (text) {
                                    if (text.trim().isNotEmpty) {
                                      _handleSendPressed(types.PartialText(text: text));
                                    }
                                  },
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  _isListening ? Icons.mic : Icons.mic_none,
                                  color: _isListening 
                                      ? OptiTheme.error 
                                      : OptiTheme.onSurface.withOpacity(0.6),
                                ),
                                onPressed: _startListening,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: OptiTheme.spacingSm),
                      Container(
                        decoration: const BoxDecoration(
                          color: Color(0xB60F3460),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.send,
                            color: OptiTheme.onPrimary,
                            size: 20,
                          ),
                          onPressed: () {
                            // Send button is handled by the text field submission
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    try {
      _speech.stop();
    } catch (e) {
      debugPrint('Error stopping speech: $e');
    }
    super.dispose();
  }
}