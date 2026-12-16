import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../database/database_helper.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showInformation(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: AppTheme.textTheme.titleLarge),
        content: Text(
          message,
          style: AppTheme.textTheme.bodyMedium?.copyWith(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Logout', style: AppTheme.textTheme.titleLarge),
        content: const Text(
          'Are you sure you want to log out of Aurel Health?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !context.mounted) return;

    try {
      await DatabaseHelper.instance.logoutUser();

      if (!context.mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Logout failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: AppTheme.textTheme.titleLarge),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.screenPadding),
        children: [
          Text('General', style: AppTheme.textTheme.titleLarge),

          const SizedBox(height: 12),

          _SettingsTile(
            icon: Icons.info_outline,
            title: 'About Aurel Health',
            subtitle: 'Learn about the application',
            onTap: () => _showInformation(
              context,
              title: 'About Aurel Health',
              message:
                  'Aurel Health is a personal health record and medical '
                  'handoff application. It helps users organize medical '
                  'history, medications, investigations, documents, '
                  'referrals and medical handoffs.',
            ),
          ),

          const SizedBox(height: 24),

          Text('Privacy & Data', style: AppTheme.textTheme.titleLarge),

          const SizedBox(height: 12),

          _SettingsTile(
            icon: Icons.lock_outline,
            title: 'Privacy Information',
            subtitle: 'Learn how your information is handled',
            onTap: () => _showInformation(
              context,
              title: 'Privacy Information',
              message:
                  'This application currently stores health records '
                  'in a local SQLite database. It does not currently '
                  'provide cloud synchronization or online account '
                  'backup. This academic project has not undergone '
                  'a formal security audit. Avoid entering real '
                  'sensitive medical information in demonstration use.',
            ),
          ),

          _SettingsTile(
            icon: Icons.storage_outlined,
            title: 'Data & Storage',
            subtitle: 'Understand where your records are stored',
            onTap: () => _showInformation(
              context,
              title: 'Data & Storage',
              message:
                  'Patient details, medical records and other saved '
                  'information are stored in the local application '
                  'database. Uploaded document data is also stored '
                  'in the database. Data availability depends on '
                  'the device or browser storage.',
            ),
          ),

          const SizedBox(height: 24),

          Text('Support', style: AppTheme.textTheme.titleLarge),

          const SizedBox(height: 12),

          _SettingsTile(
            icon: Icons.help_outline,
            title: 'Help & Support',
            subtitle: 'Application information and assistance',
            onTap: () => _showInformation(
              context,
              title: 'Help & Support',
              message:
                  'Aurel Health is an academic project. '
                  'Support contact details are not configured yet.',
            ),
          ),

          const SizedBox(height: 24),

          Text('Account', style: AppTheme.textTheme.titleLarge),

          const SizedBox(height: 12),

          _SettingsTile(
            icon: Icons.logout,
            title: 'Logout',
            subtitle: 'Sign out of your Aurel Health account',
            onTap: () => _logout(context),
          ),

          const SizedBox(height: 30),

          Center(
            child: Column(
              children: [
                const Icon(
                  Icons.favorite_outline,
                  color: AppTheme.primaryColor,
                  size: 30,
                ),

                const SizedBox(height: 8),

                Text('Aurel Health', style: AppTheme.textTheme.titleMedium),

                const SizedBox(height: 4),

                Text(
                  'Version 1.0.0',
                  style: AppTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        side: const BorderSide(color: AppTheme.lavender),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: AppTheme.lavender,
          child: Icon(icon, color: AppTheme.primaryColor),
        ),
        title: Text(title, style: AppTheme.textTheme.titleMedium),
        subtitle: Text(
          subtitle,
          style: AppTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.mutedText,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: AppTheme.primaryLight,
        ),
        onTap: onTap,
      ),
    );
  }
}
