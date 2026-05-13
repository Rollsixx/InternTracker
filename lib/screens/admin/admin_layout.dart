import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/internship_provider.dart';
import '../../utils/constants.dart';

class AdminLayout extends StatefulWidget {
  final Widget child;
  final String currentRoute;

  const AdminLayout({
    super.key,
    required this.child,
    required this.currentRoute,
  });

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  bool _isCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 800;

    if (!isWideScreen) {
      return _buildMobileLayout(authProvider);
    }

    return _buildDesktopLayout(authProvider);
  }

  Widget _buildDesktopLayout(AuthProvider authProvider) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Row(
        children: [
          _buildSidebar(authProvider),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(authProvider),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(AuthProvider authProvider) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: _isCollapsed ? 80 : 260,
      decoration: BoxDecoration(
        color: const Color(0xFF1F3864),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSidebarHeader(),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _buildNavItem(
                  icon: Icons.dashboard,
                  label: 'Dashboard',
                  route: '/admin',
                  isSelected: widget.currentRoute == '/admin',
                ),
                _buildNavItem(
                  icon: Icons.work,
                  label: 'Manage Internships',
                  route: '/admin/internships',
                  isSelected: widget.currentRoute.startsWith(
                    '/admin/internships',
                  ),
                ),
                _buildNavItem(
                  icon: Icons.people,
                  label: 'Manage Students',
                  route: '/admin/students',
                  isSelected: widget.currentRoute.startsWith('/admin/students'),
                ),
                _buildNavItem(
                  icon: Icons.dashboard_customize,
                  label: 'Internship Board',
                  route: '/admin/board',
                  isSelected: widget.currentRoute.startsWith('/admin/board'),
                ),
                const Divider(color: Colors.white24, height: 32),
                _buildNavItem(
                  icon: Icons.analytics,
                  label: 'Statistics',
                  route: '/admin/statistics',
                  isSelected: widget.currentRoute == '/admin/statistics',
                ),
                _buildNavItem(
                  icon: Icons.settings,
                  label: 'Settings',
                  route: '/admin/settings',
                  isSelected: widget.currentRoute == '/admin/settings',
                ),
              ],
            ),
          ),
          _buildSidebarFooter(authProvider),
        ],
      ),
    );
  }

  Widget _buildSidebarHeader() {
    return Container(
      height: 70,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.admin_panel_settings,
              color: Colors.white,
              size: 24,
            ),
          ),
          if (!_isCollapsed) ...[
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'InternTrack',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Admin Panel',
                    style: TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required String route,
    required bool isSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: isSelected ? Colors.white.withAlpha(25) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () => context.go(route),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 48,
            padding: EdgeInsets.symmetric(horizontal: _isCollapsed ? 0 : 16),
            child: Row(
              mainAxisAlignment: _isCollapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  color: isSelected ? Colors.white : Colors.white60,
                  size: 22,
                ),
                if (!_isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarFooter(AuthProvider authProvider) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white.withAlpha(25))),
      ),
      child: Column(
        children: [
          if (!_isCollapsed) ...[
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white.withAlpha(25),
                  child: Text(
                    (authProvider.userData?['displayName'] ??
                            authProvider.user?.displayName ??
                            'A')[0]
                        .toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authProvider.userData?['displayName'] ??
                            authProvider.user?.displayName ??
                            'Admin',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Administrator',
                        style: TextStyle(
                          color: Colors.white.withAlpha(150),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => _showLogoutDialog(context),
              icon: Icon(
                Icons.logout,
                color: Colors.white.withAlpha(180),
                size: 18,
              ),
              label: Text(
                _isCollapsed ? '' : 'Logout',
                style: TextStyle(color: Colors.white.withAlpha(180)),
              ),
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: _isCollapsed ? 12 : 8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(AuthProvider authProvider) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(_isCollapsed ? Icons.menu_open : Icons.menu),
            onPressed: () => setState(() => _isCollapsed = !_isCollapsed),
          ),
          const SizedBox(width: 8),
          Text(
            _getPageTitle(),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F3864),
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.go('/notifications'),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary.withAlpha(25),
            child: Text(
              (authProvider.userData?['displayName'] ??
                      authProvider.user?.displayName ??
                      'A')[0]
                  .toUpperCase(),
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(AuthProvider authProvider) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(_getPageTitle()),
        backgroundColor: const Color(0xFF1F3864),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.go('/notifications'),
          ),
        ],
      ),
      drawer: Drawer(child: _buildMobileDrawer(authProvider)),
      body: widget.child,
    );
  }

  Widget _buildMobileDrawer(AuthProvider authProvider) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        DrawerHeader(
          decoration: const BoxDecoration(color: Color(0xFF1F3864)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white24,
                child: Icon(
                  Icons.admin_panel_settings,
                  size: 32,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                authProvider.userData?['displayName'] ??
                    authProvider.user?.displayName ??
                    'Admin',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Administrator',
                style: TextStyle(
                  color: Colors.white.withAlpha(180),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        _buildDrawerItem(
          Icons.dashboard,
          'Dashboard',
          '/admin',
          widget.currentRoute == '/admin',
        ),
        _buildDrawerItem(
          Icons.work,
          'Manage Internships',
          '/admin/internships',
          widget.currentRoute.startsWith('/admin/internships'),
        ),
        _buildDrawerItem(
          Icons.people,
          'Manage Students',
          '/admin/students',
          widget.currentRoute.startsWith('/admin/students'),
        ),
        _buildDrawerItem(
          Icons.dashboard_customize,
          'Internship Board',
          '/admin/board',
          widget.currentRoute.startsWith('/admin/board'),
        ),
        const Divider(),
        _buildDrawerItem(
          Icons.analytics,
          'Statistics',
          '/admin/statistics',
          widget.currentRoute == '/admin/statistics',
        ),
        const Divider(),
        _buildDrawerItem(
          Icons.settings,
          'Settings',
          '/admin/settings',
          widget.currentRoute == '/admin/settings',
        ),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Logout', style: TextStyle(color: Colors.red)),
          onTap: () => _showLogoutDialog(context),
        ),
      ],
    );
  }

  Widget _buildDrawerItem(
    IconData icon,
    String title,
    String route,
    bool isSelected,
  ) {
    return ListTile(
      leading: Icon(icon, color: isSelected ? AppColors.primary : null),
      title: Text(
        title,
        style: TextStyle(fontWeight: isSelected ? FontWeight.bold : null),
      ),
      selected: isSelected,
      onTap: () {
        Navigator.pop(context);
        context.go(route);
      },
    );
  }

  String _getPageTitle() {
    switch (widget.currentRoute) {
      case '/admin':
        return 'Dashboard';
      case '/admin/internships':
        return 'Manage Internships';
      case '/admin/students':
        return 'Manage Students';
      case '/admin/board':
        return 'Internship Board';
      case '/admin/statistics':
        return 'Statistics';
      case '/admin/settings':
        return 'Settings';
      default:
        return 'Admin';
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              context.read<InternshipProvider>().reset();
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
