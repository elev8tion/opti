import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/app_state_provider.dart';
import '../../core/theme.dart';
import '../../widgets/themed_dialog.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Notification settings
  bool _pushNotifications = true;
  bool _emailNotifications = true;
  bool _shiftReminders = true;
  
  // Schedule preferences
  String _preferredShift = 'morning';
  int _maxHoursPerWeek = 40;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
  
  // App settings
  bool _isDarkMode = false;
  String _language = 'English';

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    
    return Scaffold(
      backgroundColor: OptiTheme.background,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: OptiTheme.surface,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: Semantics(
          label: 'Back to home',
          hint: 'Navigate back to home screen',
          button: true,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () {
              context.read<AppStateProvider>().setNavigationIndex(0);
              context.go('/');
            },
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Profile Section
            _buildProfileSection(user),
            const SizedBox(height: OptiTheme.spacingLg),
            
            // Schedule Preferences Section
            _buildSectionContainer(
              title: 'Schedule Preferences',
              icon: Icons.schedule_rounded,
              children: [
                _buildWorkingHoursTile(),
                _buildDivider(),
                _buildMaxHoursTile(),
                _buildDivider(),
                _buildPreferredShiftTile(),
              ],
            ),
            const SizedBox(height: OptiTheme.spacingMd),
            
            // Notifications Section
            _buildSectionContainer(
              title: 'Notifications',
              icon: Icons.notifications_rounded,
              children: [
                _buildSwitchTile(
                  title: 'Push Notifications',
                  subtitle: 'Receive alerts for shifts and updates',
                  value: _pushNotifications,
                  onChanged: (value) {
                    setState(() {
                      _pushNotifications = value;
                    });
                  },
                ),
                _buildDivider(),
                _buildSwitchTile(
                  title: 'Email Notifications',
                  subtitle: 'Get schedule updates via email',
                  value: _emailNotifications,
                  onChanged: (value) {
                    setState(() {
                      _emailNotifications = value;
                    });
                  },
                ),
                _buildDivider(),
                _buildSwitchTile(
                  title: 'Shift Reminders',
                  subtitle: 'Reminder 30 minutes before shift',
                  value: _shiftReminders,
                  onChanged: (value) {
                    setState(() {
                      _shiftReminders = value;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: OptiTheme.spacingMd),
            
            // App Settings Section
            _buildSectionContainer(
              title: 'App Settings',
              icon: Icons.settings_applications_rounded,
              children: [
                _buildSwitchTile(
                  title: 'Dark Mode',
                  subtitle: 'Use dark theme',
                  value: _isDarkMode,
                  onChanged: (value) {
                    setState(() {
                      _isDarkMode = value;
                    });
                  },
                ),
                _buildDivider(),
                _buildLanguageTile(),
              ],
            ),
            const SizedBox(height: OptiTheme.spacingMd),
            
            // About Section
            _buildSectionContainer(
              title: 'About',
              icon: Icons.info_rounded,
              children: [
                _buildListTile(
                  title: 'App Version',
                  subtitle: '1.0.0',
                  onTap: () {},
                ),
                _buildDivider(),
                _buildListTile(
                  title: 'Terms of Service',
                  onTap: () {
                    // Navigate to terms
                  },
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: OptiTheme.primary,
                  ),
                ),
                _buildDivider(),
                _buildListTile(
                  title: 'Privacy Policy',
                  onTap: () {
                    // Navigate to privacy policy
                  },
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: OptiTheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: OptiTheme.spacingXl),
            
            // Logout Button
            _buildLogoutButton(context, authProvider),
            const SizedBox(height: OptiTheme.spacingXl * 2),
          ],
        ),
      ),
    );
  }
  
  Widget _buildProfileSection(user) {
    final initials = user != null 
        ? user.name.split(' ').map((n) => n.isNotEmpty ? n[0] : '').join().toUpperCase()
        : 'U';
    
    return Container(
      margin: const EdgeInsets.all(OptiTheme.spacingMd),
      padding: const EdgeInsets.all(OptiTheme.spacingLg),
      decoration: BoxDecoration(
        color: OptiTheme.surface,
        borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
        border: Border.all(
          color: OptiTheme.onSurface.withValues(alpha: 0.1),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: OptiTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(OptiTheme.radiusRound),
              border: Border.all(
                color: OptiTheme.primary,
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                initials,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: OptiTheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: OptiTheme.spacingMd),
          
          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.name ?? 'User Name',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: OptiTheme.onSurface,
                  ),
                ),
                const SizedBox(height: OptiTheme.spacingXs),
                Text(
                  user?.email ?? 'user@example.com',
                  style: TextStyle(
                    fontSize: 14,
                    color: OptiTheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: OptiTheme.spacingXs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: OptiTheme.spacingSm,
                    vertical: OptiTheme.spacingXs,
                  ),
                  decoration: BoxDecoration(
                    color: OptiTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(OptiTheme.radiusRound),
                  ),
                  child: Text(
                    user?.role ?? 'Staff',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: OptiTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Edit Button
          Semantics(
            label: 'Edit profile',
            hint: 'Edit your profile information',
            button: true,
            child: IconButton(
              onPressed: () {
                // Navigate to edit profile
                context.push('/profile/edit');
              },
              icon: Container(
                padding: const EdgeInsets.all(OptiTheme.spacingSm),
                decoration: BoxDecoration(
                  color: OptiTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(OptiTheme.radiusMd),
                  border: Border.all(
                    color: OptiTheme.primary,
                    width: 1.5,
                  ),
                ),
                child: const Icon(
                  Icons.edit_rounded,
                  color: OptiTheme.primary,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSectionContainer({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: OptiTheme.spacingMd),
      decoration: BoxDecoration(
        color: OptiTheme.surface,
        borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
        border: Border.all(
          color: OptiTheme.onSurface.withValues(alpha: 0.1),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(OptiTheme.spacingMd),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: OptiTheme.primary,
                  size: 24,
                ),
                const SizedBox(width: OptiTheme.spacingSm),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: OptiTheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }
  
  Widget _buildListTile({
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          color: OptiTheme.onSurface,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: OptiTheme.onSurface.withValues(alpha: 0.7),
              ),
            )
          : null,
      trailing: trailing,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: OptiTheme.spacingMd,
        vertical: OptiTheme.spacingXs,
      ),
    );
  }
  
  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          color: OptiTheme.onSurface,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: OptiTheme.onSurface.withValues(alpha: 0.7),
        ),
      ),
      trailing: Semantics(
        label: '$title switch',
        value: value ? 'On' : 'Off',
        hint: value ? 'Double tap to turn off' : 'Double tap to turn on',
        toggled: value,
        child: CupertinoSwitch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: OptiTheme.primary,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: OptiTheme.spacingMd,
        vertical: OptiTheme.spacingXs,
      ),
    );
  }
  
  Widget _buildWorkingHoursTile() {
    return ListTile(
      title: const Text(
        'Working Hours',
        style: TextStyle(
          fontSize: 16,
          color: OptiTheme.onSurface,
        ),
      ),
      subtitle: Text(
        '${_startTime.format(context)} - ${_endTime.format(context)}',
        style: TextStyle(
          fontSize: 14,
          color: OptiTheme.onSurface.withValues(alpha: 0.7),
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16,
        color: OptiTheme.primary,
      ),
      onTap: () async {
        final TimeOfDay? pickedStart = await showTimePicker(
          context: context,
          initialTime: _startTime,
        );
        if (pickedStart != null && mounted) {
          final TimeOfDay? pickedEnd = await showTimePicker(
            context: context,
            initialTime: _endTime,
          );
          if (pickedEnd != null) {
            setState(() {
              _startTime = pickedStart;
              _endTime = pickedEnd;
            });
          }
        }
      },
      contentPadding: const EdgeInsets.symmetric(
        horizontal: OptiTheme.spacingMd,
        vertical: OptiTheme.spacingXs,
      ),
    );
  }
  
  Widget _buildMaxHoursTile() {
    return ListTile(
      title: const Text(
        'Max Hours per Week',
        style: TextStyle(
          fontSize: 16,
          color: OptiTheme.onSurface,
        ),
      ),
      subtitle: Text(
        '$_maxHoursPerWeek hours',
        style: TextStyle(
          fontSize: 14,
          color: OptiTheme.onSurface.withValues(alpha: 0.7),
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: _maxHoursPerWeek > 10
                ? () {
                    setState(() {
                      _maxHoursPerWeek -= 5;
                    });
                  }
                : null,
            icon: const Icon(Icons.remove_circle_outline_rounded),
            color: OptiTheme.primary,
          ),
          IconButton(
            onPressed: _maxHoursPerWeek < 60
                ? () {
                    setState(() {
                      _maxHoursPerWeek += 5;
                    });
                  }
                : null,
            icon: const Icon(Icons.add_circle_outline_rounded),
            color: OptiTheme.primary,
          ),
        ],
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: OptiTheme.spacingMd,
        vertical: OptiTheme.spacingXs,
      ),
    );
  }
  
  Widget _buildPreferredShiftTile() {
    return ListTile(
      title: const Text(
        'Preferred Shifts',
        style: TextStyle(
          fontSize: 16,
          color: OptiTheme.onSurface,
        ),
      ),
      subtitle: Text(
        _preferredShift == 'morning' ? 'Morning' :
        _preferredShift == 'afternoon' ? 'Afternoon' : 'Evening',
        style: TextStyle(
          fontSize: 14,
          color: OptiTheme.onSurface.withValues(alpha: 0.7),
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16,
        color: OptiTheme.primary,
      ),
      onTap: () {
        _showShiftPicker();
      },
      contentPadding: const EdgeInsets.symmetric(
        horizontal: OptiTheme.spacingMd,
        vertical: OptiTheme.spacingXs,
      ),
    );
  }
  
  Widget _buildLanguageTile() {
    return ListTile(
      title: const Text(
        'Language',
        style: TextStyle(
          fontSize: 16,
          color: OptiTheme.onSurface,
        ),
      ),
      subtitle: Text(
        _language,
        style: TextStyle(
          fontSize: 14,
          color: OptiTheme.onSurface.withValues(alpha: 0.7),
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16,
        color: OptiTheme.primary,
      ),
      onTap: () {
        _showLanguagePicker();
      },
      contentPadding: const EdgeInsets.symmetric(
        horizontal: OptiTheme.spacingMd,
        vertical: OptiTheme.spacingXs,
      ),
    );
  }
  
  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: OptiTheme.onSurface.withValues(alpha: 0.1),
      indent: OptiTheme.spacingMd,
      endIndent: OptiTheme.spacingMd,
    );
  }
  
  Widget _buildLogoutButton(BuildContext context, AuthProvider authProvider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: OptiTheme.spacingMd),
      child: ElevatedButton(
        onPressed: () async {
          // Show confirmation dialog
          final shouldLogout = await showThemedDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Logout'),
              content: const Text('Are you sure you want to logout?'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: OptiTheme.error,
                  ),
                  child: const Text('Logout'),
                ),
              ],
            ),
          );
          
          if (shouldLogout == true) {
            await authProvider.signOut();
            if (context.mounted) {
              context.go('/login');
            }
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: OptiTheme.error,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(OptiTheme.radiusMd),
          ),
        ),
        child: const Text(
          'Logout',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
  
  void _showShiftPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: OptiTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(OptiTheme.radiusXl),
        ),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(OptiTheme.spacingMd),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Preferred Shift',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: OptiTheme.onSurface,
                ),
              ),
              const SizedBox(height: OptiTheme.spacingMd),
              ListTile(
                title: const Text('Morning (6 AM - 2 PM)'),
                leading: Radio<String>(
                  value: 'morning',
                  groupValue: _preferredShift,
                  onChanged: (value) {
                    setState(() {
                      _preferredShift = value!;
                    });
                    Navigator.pop(context);
                  },
                ),
                onTap: () {
                  setState(() {
                    _preferredShift = 'morning';
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Afternoon (2 PM - 10 PM)'),
                leading: Radio<String>(
                  value: 'afternoon',
                  groupValue: _preferredShift,
                  onChanged: (value) {
                    setState(() {
                      _preferredShift = value!;
                    });
                    Navigator.pop(context);
                  },
                ),
                onTap: () {
                  setState(() {
                    _preferredShift = 'afternoon';
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Evening (10 PM - 6 AM)'),
                leading: Radio<String>(
                  value: 'evening',
                  groupValue: _preferredShift,
                  onChanged: (value) {
                    setState(() {
                      _preferredShift = value!;
                    });
                    Navigator.pop(context);
                  },
                ),
                onTap: () {
                  setState(() {
                    _preferredShift = 'evening';
                  });
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: OptiTheme.spacingMd),
            ],
          ),
        );
      },
    );
  }
  
  void _showLanguagePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: OptiTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(OptiTheme.radiusXl),
        ),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(OptiTheme.spacingMd),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Language',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: OptiTheme.onSurface,
                ),
              ),
              const SizedBox(height: OptiTheme.spacingMd),
              ListTile(
                title: const Text('English'),
                leading: Radio<String>(
                  value: 'English',
                  groupValue: _language,
                  onChanged: (value) {
                    setState(() {
                      _language = value!;
                    });
                    Navigator.pop(context);
                  },
                ),
                onTap: () {
                  setState(() {
                    _language = 'English';
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Spanish'),
                leading: Radio<String>(
                  value: 'Spanish',
                  groupValue: _language,
                  onChanged: (value) {
                    setState(() {
                      _language = value!;
                    });
                    Navigator.pop(context);
                  },
                ),
                onTap: () {
                  setState(() {
                    _language = 'Spanish';
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('French'),
                leading: Radio<String>(
                  value: 'French',
                  groupValue: _language,
                  onChanged: (value) {
                    setState(() {
                      _language = value!;
                    });
                    Navigator.pop(context);
                  },
                ),
                onTap: () {
                  setState(() {
                    _language = 'French';
                  });
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: OptiTheme.spacingMd),
            ],
          ),
        );
      },
    );
  }
}