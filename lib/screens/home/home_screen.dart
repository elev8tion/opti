import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../widgets/opti_logo.dart';
import '../../providers/auth_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/app_state_provider.dart';
import '../../core/theme.dart';
import '../../widgets/schedule_card.dart';
import '../../widgets/stats_card.dart';
import '../../utils/performance_monitor.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with PerformanceAware {
  @override
  void initState() {
    super.initState();
    // Data is now loaded from Supabase in ScheduleProvider constructor
    startPerformanceMonitoring();
  }

  Future<void> _generateSchedule(ScheduleProvider scheduleProvider) async {
    await scheduleProvider.generateSchedule(
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 7)),
    );
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Schedule generated successfully!'),
        backgroundColor: OptiTheme.success,
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final scheduleProvider = context.watch<ScheduleProvider>();
    final appState = context.watch<AppStateProvider>();
    
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header with RepaintBoundary for performance
            RepaintBoundary(
              child: _HomeHeader(
                authProvider: authProvider,
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  if (scheduleProvider.currentSchedule != null) {
                    await scheduleProvider.generateSchedule(
                      startDate: DateTime.now(),
                      endDate: DateTime.now().add(const Duration(days: 7)),
                    );
                  }
                },
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: RepaintBoundary(
                        child: _WelcomeSection(
                          userName: authProvider.currentUser?.name.split(' ').first,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: RepaintBoundary(
                        child: _StatsSection(
                          scheduleProvider: scheduleProvider,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(OptiTheme.spacingMd),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Quick Actions',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ],
                            ),
                            const SizedBox(height: OptiTheme.spacingMd),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
                              child: Row(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Expanded(
                                    child: Semantics(
                                      label: 'Generate schedule button',
                                      hint: 'Tap to automatically generate an optimal schedule for the next week',
                                      button: true,
                                      child: _QuickActionButton(
                                        icon: Icons.auto_awesome,
                                        label: 'Generate Schedule',
                                        onTap: () {
                                          _generateSchedule(scheduleProvider);
                                        },
                                        isPrimary: true,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Semantics(
                                      label: 'AI assistant button',
                                      hint: 'Navigate to AI chat assistant for scheduling help',
                                      button: true,
                                      child: _QuickActionButton(
                                        icon: Icons.chat_outlined,
                                        label: 'Ask AI Assistant',
                                        onTap: () => context.go('/chat'),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (scheduleProvider.currentSchedule != null)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(OptiTheme.spacingMd),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Today\'s Schedule',
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                  Semantics(
                                    label: 'View all schedules',
                                    hint: 'Navigate to the full schedule view',
                                    button: true,
                                    child: TextButton(
                                      onPressed: () => context.go('/schedule'),
                                      child: const Text('View All'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: OptiTheme.spacingMd),
                              ...scheduleProvider.getScheduleForDate(DateTime.now())
                                  .take(3)
                                  .map((assignment) => Padding(
                                    padding: const EdgeInsets.only(bottom: OptiTheme.spacingSm),
                                    child: ScheduleCard(assignment: assignment),
                                  )),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: OptiTheme.onSurface.withValues(alpha: 0.1),
              width: 1.5,
            ),
          ),
        ),
        child: Semantics(
          label: 'Main navigation',
          hint: 'Navigation bar with ${appState.currentNavigationIndex == 0 ? "Home" : appState.currentNavigationIndex == 1 ? "Schedule" : appState.currentNavigationIndex == 2 ? "Employees" : "AI Chat"} selected',
          child: NavigationBar(
            selectedIndex: appState.currentNavigationIndex,
            onDestinationSelected: (index) {
              appState.setNavigationIndex(index);
              switch (index) {
                case 0:
                  context.go('/');
                  break;
                case 1:
                  context.go('/schedule');
                  break;
                case 2:
                  context.go('/employees');
                  break;
                case 3:
                  context.go('/chat');
                  break;
              }
            },
            indicatorColor: const Color(0xB60F3460),
            surfaceTintColor: Colors.transparent,
            backgroundColor: OptiTheme.surface,
            destinations: [
              NavigationDestination(
                icon: Semantics(
                  label: 'Home tab',
                  hint: 'Navigate to home screen',
                  excludeSemantics: true,
                  child: const Icon(Icons.home_outlined),
                ),
                selectedIcon: Semantics(
                  label: 'Home tab selected',
                  excludeSemantics: true,
                  child: const Icon(Icons.home),
                ),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Semantics(
                  label: 'Schedule tab',
                  hint: 'Navigate to schedule screen',
                  excludeSemantics: true,
                  child: const Icon(Icons.calendar_today_outlined),
                ),
                selectedIcon: Semantics(
                  label: 'Schedule tab selected',
                  excludeSemantics: true,
                  child: const Icon(Icons.calendar_today),
                ),
                label: 'Schedule',
              ),
              NavigationDestination(
                icon: Semantics(
                  label: 'Employees tab',
                  hint: 'Navigate to employees screen',
                  excludeSemantics: true,
                  child: const Icon(Icons.people_outline),
                ),
                selectedIcon: Semantics(
                  label: 'Employees tab selected',
                  excludeSemantics: true,
                  child: const Icon(Icons.people),
                ),
                label: 'Employees',
              ),
              NavigationDestination(
                icon: Semantics(
                  label: 'AI Chat tab',
                  hint: 'Navigate to AI assistant chat',
                  excludeSemantics: true,
                  child: const Icon(Icons.chat_bubble_outline),
                ),
                selectedIcon: Semantics(
                  label: 'AI Chat tab selected',
                  excludeSemantics: true,
                  child: const Icon(Icons.chat_bubble),
                ),
                label: 'AI Chat',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;
  
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });
  
  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: isPrimary 
              ? const Color(0xB60F3460) 
              : const Color.fromRGBO(255, 255, 255, 0.3),
          boxShadow: isPrimary ? null : const [
            BoxShadow(
              blurRadius: 5,
              color: Color.fromRGBO(15, 52, 96, 0.2),
              offset: Offset(1, 2),
            ),
          ],
          borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
          border: Border.all(
            color: isPrimary 
                ? OptiTheme.accent 
                : const Color.fromRGBO(255, 255, 255, 0.2),
            width: 1.5,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isPrimary ? OptiTheme.surface : OptiTheme.onSurface,
                  size: 24,
                ),
                const SizedBox(height: 4),
                Flexible(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: isPrimary ? OptiTheme.surface : OptiTheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Performance-optimized home screen widgets
class _HomeHeader extends StatelessWidget {
  final AuthProvider authProvider;

  const _HomeHeader({
    required this.authProvider,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(OptiTheme.spacingMd),
      decoration: const BoxDecoration(
        color: OptiTheme.surface,
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(15, 52, 96, 0.1),
            offset: Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        children: [
          const OptiLogo(size: 30),
          const Spacer(),
          Semantics(
            label: 'Notifications',
            hint: 'View your notifications and alerts',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {},
            ),
          ),
          Semantics(
            label: 'User profile settings',
            hint: 'Navigate to settings and profile page',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.account_circle_outlined),
              onPressed: () => context.go('/settings'),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeSection extends StatelessWidget {
  final String? userName;

  const _WelcomeSection({
    this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(OptiTheme.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back${userName != null ? ', $userName' : ''}!',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: OptiTheme.spacingXs),
          Text(
            'Here\'s your workforce overview',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color.fromRGBO(33, 33, 33, 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsSection extends StatelessWidget {
  final ScheduleProvider scheduleProvider;

  const _StatsSection({
    required this.scheduleProvider,
  });

  @override
  Widget build(BuildContext context) {
    // Pre-compute coverage calculation for better performance
    final coverage = scheduleProvider.currentSchedule != null
        ? ((scheduleProvider.currentSchedule!.assignments.length / 
           scheduleProvider.availableShifts.length) * 100).toStringAsFixed(0)
        : '0';

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, OptiTheme.spacingMd),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              Expanded(
                child: RepaintBoundary(
                  child: Semantics(
                    label: 'Total shifts statistic',
                    value: '${scheduleProvider.availableShifts.length} shifts',
                    hint: 'Shows the total number of available shifts',
                    child: StatsCard(
                      title: 'Total Shifts',
                      value: scheduleProvider.availableShifts.length.toString(),
                      icon: Icons.calendar_today_outlined,
                      color: OptiTheme.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: RepaintBoundary(
                  child: Semantics(
                    label: 'Total employees statistic',
                    value: '${scheduleProvider.employees.length} employees',
                    hint: 'Shows the total number of employees in the system',
                    child: StatsCard(
                      title: 'Employees',
                      value: scheduleProvider.employees.length.toString(),
                      icon: Icons.people_outlined,
                      color: OptiTheme.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: OptiTheme.spacingMd),
          Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              Expanded(
                child: RepaintBoundary(
                  child: Semantics(
                    label: 'Schedule coverage statistic',
                    value: '$coverage percent coverage',
                    hint: 'Shows the percentage of shifts that are currently covered by employees',
                    child: StatsCard(
                      title: 'Coverage',
                      value: coverage,
                      icon: Icons.check_circle_outlined,
                      color: OptiTheme.success,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: RepaintBoundary(
                  child: Semantics(
                    label: 'Schedule conflicts statistic',
                    value: '${scheduleProvider.lastAnalysis?['conflicts']?.length.toString() ?? '1'} conflicts',
                    hint: 'Shows the number of scheduling conflicts that need attention',
                    child: StatsCard(
                      title: 'Conflicts',
                      value: scheduleProvider.lastAnalysis?['conflicts']?.length.toString() ?? '1',
                      icon: Icons.warning_outlined,
                      color: OptiTheme.warning,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}