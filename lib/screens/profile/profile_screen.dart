import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/internship_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/constants.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(AppStrings.profile),
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/profile/edit'),
          ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          final user = auth.user;
          final userData = auth.userData;
          final displayName =
              userData?['displayName'] as String? ??
              user?.displayName ??
              'User';
          final course = userData?['course'] as String?;
          final yearLevel = userData?['yearLevel'] as String?;
          final phone = userData?['phone'] as String?;
          final resumeUrl = userData?['resumeUrl'] as String?;
          final avatarUrl = userData?['avatarUrl'] as String?;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.paddingLarge),
            child: Column(
              children: [
                const SizedBox(height: 16),
                _buildAvatar(avatarUrl, theme),
                const SizedBox(height: 16),
                Text(
                  displayName,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? '',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
                if (course != null && course.isNotEmpty ||
                    yearLevel != null) ...[
                  const SizedBox(height: 8),
                  _buildAcademicBadge(course, yearLevel),
                ],
                const SizedBox(height: 24),
                _buildProfileCard(
                  context,
                  theme,
                  title: 'Personal Information',
                  icon: Icons.person_outline,
                  children: [
                    _buildInfoTile(
                      Icons.badge_outlined,
                      'Name',
                      userData?['displayName'] ??
                          user?.displayName ??
                          'Not set',
                      theme,
                    ),
                    _buildInfoTile(
                      Icons.email_outlined,
                      'Email',
                      user?.email ?? 'Not set',
                      theme,
                    ),
                    _buildInfoTile(
                      Icons.phone_outlined,
                      'Phone',
                      phone ?? 'Not set',
                      theme,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildProfileCard(
                  context,
                  theme,
                  title: 'Academic Information',
                  icon: Icons.school_outlined,
                  children: [
                    _buildInfoTile(
                      Icons.menu_book_outlined,
                      'Course',
                      course ?? 'Not set',
                      theme,
                    ),
                    _buildInfoTile(
                      Icons.calendar_today_outlined,
                      'Year Level',
                      yearLevel != null
                          ? YearLevels.getDisplayName(yearLevel)
                          : 'Not set',
                      theme,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildProfileCard(
                  context,
                  theme,
                  title: 'Resume',
                  icon: Icons.description_outlined,
                  children: [
                    _buildInfoTile(
                      Icons.link,
                      'Resume URL',
                      resumeUrl ?? 'Not set',
                      theme,
                      isLink: resumeUrl != null && resumeUrl.isNotEmpty,
                      onTap: resumeUrl != null && resumeUrl.isNotEmpty
                          ? () => _launchUrl(resumeUrl)
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSettingsCard(context, theme),
                const SizedBox(height: 24),
                _buildLogoutButton(context),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvatar(String? avatarUrl, ThemeData theme) {
    return Stack(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: AppColors.primary.withAlpha(25),
          backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty
              ? NetworkImage(avatarUrl)
              : null,
          child: avatarUrl == null || avatarUrl.isEmpty
              ? Icon(
                  Icons.person,
                  size: 50,
                  color: theme.brightness == Brightness.dark
                      ? AppColors.primaryLight
                      : AppColors.primary,
                )
              : null,
        ),
      ],
    );
  }

  Widget _buildAcademicBadge(String? course, String? yearLevel) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      children: [
        if (course != null && course.isNotEmpty)
          Chip(
            label: Text(course, style: const TextStyle(fontSize: 12)),
            backgroundColor: AppColors.primary.withAlpha(25),
            labelStyle: const TextStyle(color: AppColors.primary),
            side: BorderSide.none,
          ),
        if (yearLevel != null)
          Chip(
            label: Text(
              'Year $yearLevel',
              style: const TextStyle(fontSize: 12),
            ),
            backgroundColor: AppColors.statusApplied.withAlpha(25),
            labelStyle: const TextStyle(color: AppColors.statusApplied),
            side: BorderSide.none,
          ),
      ],
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    ThemeData theme, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: theme.brightness == Brightness.dark
              ? Colors.grey[800]!
              : Colors.grey[300]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoTile(
    IconData icon,
    String label,
    String value,
    ThemeData theme, {
    bool isLink = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey[500]),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      color: isLink
                          ? AppColors.primary
                          : theme.textTheme.bodyLarge?.color,
                      decoration: isLink ? TextDecoration.underline : null,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            if (isLink)
              Icon(Icons.open_in_new, size: 16, color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context, ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: theme.brightness == Brightness.dark
              ? Colors.grey[800]!
              : Colors.grey[300]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.settings_outlined, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                'Settings',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDarkModeToggle(context),
        ],
      ),
    );
  }

  Widget _buildDarkModeToggle(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return InkWell(
          onTap: () => themeProvider.toggleTheme(),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(
                  themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                  size: 20,
                  color: Colors.grey[500],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Dark Mode',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                ),
                Switch(
                  value: themeProvider.isDarkMode,
                  onChanged: (_) => themeProvider.toggleTheme(),
                  activeColor: AppColors.primary,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _showLogoutDialog(context),
        icon: const Icon(Icons.logout),
        label: const Text(AppStrings.logout),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.error,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              context.read<InternshipProvider>().reset();
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text(AppStrings.logout),
          ),
        ],
      ),
    );
  }

  void _launchUrl(String url) {
    // URL launcher would be called here
  }
}
