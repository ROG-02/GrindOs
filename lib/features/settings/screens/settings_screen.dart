// lib/features/settings/screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/constants.dart';
import '../../../data/local/database_provider.dart';
import '../widgets/settings_section.dart';
import '../widgets/settings_tile.dart';
import '../widgets/profile_header.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(
          'SETTINGS',
          style: AppTypography.screenTitle,
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile header
          const ProfileHeader(
            name: 'Aditya',
            level: 3,
            totalXp: 275,
            memberSince: 'April 2026',
          ),

          AppSpacing.gapV24,

          // Account section
          SettingsSection(
            title: 'ACCOUNT',
            children: [
              SettingsTile(
                icon: Icons.person_outline_rounded,
                title: 'Edit Profile',
                onTap: () {},
              ),
              SettingsTile(
                icon: Icons.email_outlined,
                title: 'Change Email',
                subtitle: 'aditya@example.com',
                onTap: () {},
              ),
              SettingsTile(
                icon: Icons.lock_outline_rounded,
                title: 'Change Password',
                onTap: () {},
              ),
            ],
          ),

          AppSpacing.gapV16,

          // Workout section
          SettingsSection(
            title: 'WORKOUT',
            children: [
              SettingsTile(
                icon: Icons.fitness_center_rounded,
                title: 'Workout Program',
                subtitle: 'PPL - Push/Pull/Legs',
                onTap: () {},
              ),
              SettingsTile(
                icon: Icons.straighten_rounded,
                title: 'Weight Unit',
                subtitle: 'Kilograms (kg)',
                onTap: () {},
              ),
              SettingsTile(
                icon: Icons.calendar_today_rounded,
                title: 'Rest Day',
                subtitle: 'Sunday',
                onTap: () {},
              ),
            ],
          ),

          AppSpacing.gapV16,

          // Notifications section
          SettingsSection(
            title: 'NOTIFICATIONS',
            children: [
              SettingsTile(
                icon: Icons.notifications_outlined,
                title: 'Daily Reminder',
                subtitle: '8:00 PM',
                trailing: Switch(
                  value: true,
                  onChanged: (value) {},
                  activeThumbColor: AppColors.complete,
                ),
              ),
              SettingsTile(
                icon: Icons.warning_amber_rounded,
                title: 'Streak Risk Alert',
                subtitle: '9:30 PM',
                trailing: Switch(
                  value: true,
                  onChanged: (value) {},
                  activeThumbColor: AppColors.complete,
                ),
              ),
              SettingsTile(
                icon: Icons.celebration_rounded,
                title: 'Weekly Summary',
                subtitle: 'Sunday 7:00 PM',
                trailing: Switch(
                  value: true,
                  onChanged: (value) {},
                  activeThumbColor: AppColors.complete,
                ),
              ),
            ],
          ),

          AppSpacing.gapV16,

          // Appearance section
          SettingsSection(
            title: 'APPEARANCE',
            children: [
              SettingsTile(
                icon: Icons.dark_mode_rounded,
                title: 'Theme',
                subtitle: 'Dark',
                onTap: () {},
              ),
              SettingsTile(
                icon: Icons.vibration_rounded,
                title: 'Haptic Feedback',
                trailing: Switch(
                  value: true,
                  onChanged: (value) {},
                  activeThumbColor: AppColors.complete,
                ),
              ),
            ],
          ),

          AppSpacing.gapV16,

          // Data section
          SettingsSection(
            title: 'DATA',
            children: [
              SettingsTile(
                icon: Icons.cloud_sync_rounded,
                title: 'Sync Status',
                subtitle: 'Last synced: Just now',
                trailing: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.complete,
                  size: 20,
                ),
              ),
              SettingsTile(
                icon: Icons.download_rounded,
                title: 'Export Data',
                onTap: () {},
              ),
              SettingsTile(
                icon: Icons.delete_outline_rounded,
                title: 'Clear Local Data',
                titleColor: AppColors.danger,
                onTap: () => _showClearDataDialog(context, ref),
              ),
            ],
          ),

          AppSpacing.gapV16,

          // About section
          SettingsSection(
            title: 'ABOUT',
            children: [
              SettingsTile(
                icon: Icons.info_outline_rounded,
                title: 'About GrindOS',
                onTap: () {},
              ),
              SettingsTile(
                icon: Icons.description_outlined,
                title: 'Terms of Service',
                onTap: () {},
              ),
              SettingsTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy',
                onTap: () {},
              ),
              SettingsTile(
                icon: Icons.star_outline_rounded,
                title: 'Rate App',
                onTap: () {},
              ),
            ],
          ),

          AppSpacing.gapV24,

          // Sign out button
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppSpacing.borderRadiusMD,
              border: Border.all(
                color: AppColors.danger.withValues(alpha: 0.3),
              ),
            ),
            child: ListTile(
              onTap: () => _showSignOutDialog(context),
              leading: const Icon(
                Icons.logout_rounded,
                color: AppColors.danger,
              ),
              title: Text(
                'Sign Out',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.danger,
                ),
              ),
            ),
          ),

          AppSpacing.gapV16,

          // Version info
          Center(
            child: Text(
              'GrindOS v1.0.0',
              style: AppTypography.caption.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ),

          AppSpacing.gapV32,
        ],
      ),
    );
  }

  void _showClearDataDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Clear Local Data?',
          style: AppTypography.cardTitle,
        ),
        content: Text(
          'This will clear all cached data. Your cloud data will remain safe.',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                final db = ref.read(databaseProvider);
                // Clear all tables
                await db.delete(db.dailyLogs).go();
                await db.delete(db.workoutSessions).go();
                await db.delete(db.exerciseLogs).go();
                await db.delete(db.progressPhotos).go();
                await db.delete(db.pendingSyncs).go();
                await db.delete(db.streakState).go();

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Local data cleared successfully'),
                      backgroundColor: AppColors.complete,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error clearing data: $e'),
                      backgroundColor: AppColors.danger,
                    ),
                  );
                }
              }
            },
            child: Text(
              'Clear',
              style: AppTypography.bodyMediumBold.copyWith(
                color: AppColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Sign Out?',
          style: AppTypography.cardTitle,
        ),
        content: Text(
          'Are you sure you want to sign out?',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await Supabase.instance.client.auth.signOut();
                // Navigation will be handled by auth state listener in app router
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error signing out: $e'),
                      backgroundColor: AppColors.danger,
                    ),
                  );
                }
              }
            },
            child: Text(
              'Sign Out',
              style: AppTypography.bodyMediumBold.copyWith(
                color: AppColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
