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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final scheduleProvider = context.read<ScheduleProvider>();
      if (scheduleProvider.availableShifts.isEmpty) {
        scheduleProvider.loadMockData();
      }
    });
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
            Container(
              padding: const EdgeInsets.all(OptiTheme.spacingMd),
              decoration: BoxDecoration(
                color: OptiTheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: OptiTheme.accent.withOpacity(0.1),
                    offset: const Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Row(
                children: [
                  const OptiLogo(size: 30),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.account_circle_outlined),
                    onPressed: () => context.go('/settings'),
                  ),
                ],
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
                      child: Padding(
                        padding: const EdgeInsets.all(OptiTheme.spacingMd),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back${authProvider.currentUser != null ? ', ${authProvider.currentUser!.name.split(' ').first}' : ''}!',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: OptiTheme.spacingXs),
                            Text(
                              'Here\'s your workforce overview',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: OptiTheme.onBackground.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 0, 4, OptiTheme.spacingMd),
                        child: Column(
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Expanded(
                                  child: StatsCard(
                                    title: 'Total Shifts',
                                    value: scheduleProvider.availableShifts.length.toString(),
                                    icon: Icons.calendar_today_outlined,
                                    color: OptiTheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: StatsCard(
                                    title: 'Employees',
                                    value: scheduleProvider.employees.length.toString(),
                                    icon: Icons.people_outlined,
                                    color: OptiTheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: OptiTheme.spacingMd),
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Expanded(
                                  child: StatsCard(
                                    title: 'Coverage',
                                    value: scheduleProvider.currentSchedule != null
                                        ? '${((scheduleProvider.currentSchedule!.assignments.length / scheduleProvider.availableShifts.length) * 100).toStringAsFixed(0)}'
                                        : '0',
                                    icon: Icons.check_circle_outlined,
                                    color: OptiTheme.success,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: StatsCard(
                                    title: 'Conflicts',
                                    value: scheduleProvider.lastAnalysis?['conflicts']?.length.toString() ?? '1',
                                    icon: Icons.warning_outlined,
                                    color: OptiTheme.warning,
                                  ),
                                ),
                              ],
                            ),
                          ],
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
                                    child: _QuickActionButton(
                                      icon: Icons.auto_awesome,
                                      label: 'Generate Schedule',
                                      onTap: () async {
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
                                      },
                                      isPrimary: true,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: _QuickActionButton(
                                      icon: Icons.chat_outlined,
                                      label: 'Ask AI Assistant',
                                      onTap: () => context.go('/chat'),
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
                                  TextButton(
                                    onPressed: () => context.go('/schedule'),
                                    child: const Text('View All'),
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
              color: OptiTheme.onSurface.withOpacity(0.1),
              width: 1.5,
            ),
          ),
        ),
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
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today),
              label: 'Schedule',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'Employees',
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline),
              selectedIcon: Icon(Icons.chat_bubble),
              label: 'AI Chat',
            ),
          ],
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
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: isPrimary 
            ? const Color(0xB60F3460) 
            : Colors.white.withValues(alpha: 0.3),
        boxShadow: isPrimary ? null : [
          BoxShadow(
            blurRadius: 5,
            color: OptiTheme.accent.withOpacity(0.2),
            offset: const Offset(1, 2),
          ),
        ],
        borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
        border: Border.all(
          color: isPrimary 
              ? OptiTheme.accent 
              : Colors.white.withValues(alpha: 0.2),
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
              Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    color: isPrimary ? OptiTheme.surface : OptiTheme.onSurface,
                    size: 24,
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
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
            ],
          ),
        ),
      ),
    );
  }
}