import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/internship_provider.dart';
import '../screens/splash_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/internships/internships_screen.dart';
import '../screens/internships/internship_detail_screen.dart';
import '../screens/internships/add_edit_internship_screen.dart';
import '../screens/deadlines/deadlines_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/internships/internship_board_screen.dart';
import '../screens/notifications/notification_center_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/admin_internships_screen.dart';
import '../screens/admin/admin_students_screen.dart';
import '../screens/admin/admin_statistics_screen.dart';
import '../screens/admin/admin_settings_screen.dart';
import '../screens/admin/admin_board_screen.dart';
import '../screens/admin/admin_layout.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter router(AuthProvider authProvider) {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/',
      refreshListenable: authProvider,
      redirect: (context, state) {
        final isAuthenticated = authProvider.isAuthenticated;
        final isAdmin = authProvider.isAdmin;
        final isOnAuthPage =
            state.matchedLocation == '/login' ||
            state.matchedLocation == '/register' ||
            state.matchedLocation == '/';
        final location = state.matchedLocation;

        if (!isAuthenticated && !isOnAuthPage) {
          return '/login';
        }

        if (isAuthenticated && isOnAuthPage) {
          return isAdmin ? '/admin' : '/dashboard';
        }

        if (isAdmin && !location.startsWith('/admin')) {
          return '/admin';
        }

        if (!isAdmin && location.startsWith('/admin')) {
          return '/dashboard';
        }

        return null;
      },
      routes: [
        GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) => MainShell(child: child),
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (context, state) => const DashboardScreen(),
            ),
            GoRoute(
              path: '/internships',
              builder: (context, state) => const InternshipsScreen(),
              routes: [
                GoRoute(
                  path: 'detail/:id',
                  builder: (context, state) {
                    final id = state.pathParameters['id']!;
                    return InternshipDetailScreen(internshipId: id);
                  },
                ),
                GoRoute(
                  path: 'add',
                  builder: (context, state) => const AddEditInternshipScreen(),
                ),
                GoRoute(
                  path: 'edit/:id',
                  builder: (context, state) {
                    final id = state.pathParameters['id']!;
                    return AddEditInternshipScreen(internshipId: id);
                  },
                ),
              ],
            ),
            GoRoute(
              path: '/board',
              builder: (context, state) => const InternshipBoardScreen(),
            ),
            GoRoute(
              path: '/deadlines',
              builder: (context, state) => const DeadlinesScreen(),
            ),
            GoRoute(
              path: '/notifications',
              builder: (context, state) => const NotificationCenterScreen(),
            ),
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (context, state) => const EditProfileScreen(),
                ),
              ],
            ),
            GoRoute(
              path: '/admin',
              builder: (context, state) => AdminLayout(
                currentRoute: '/admin',
                child: const AdminDashboardScreen(),
              ),
              routes: [
                GoRoute(
                  path: 'internships',
                  builder: (context, state) => AdminLayout(
                    currentRoute: '/admin/internships',
                    child: const AdminInternshipsScreen(),
                  ),
                ),
                GoRoute(
                  path: 'students',
                  builder: (context, state) => AdminLayout(
                    currentRoute: '/admin/students',
                    child: const AdminStudentsScreen(),
                  ),
                ),
                GoRoute(
                  path: 'board',
                  builder: (context, state) => AdminLayout(
                    currentRoute: '/admin/board',
                    child: const AdminBoardScreen(),
                  ),
                ),
                GoRoute(
                  path: 'statistics',
                  builder: (context, state) => AdminLayout(
                    currentRoute: '/admin/statistics',
                    child: const AdminStatisticsScreen(),
                  ),
                ),
                GoRoute(
                  path: 'settings',
                  builder: (context, state) => AdminLayout(
                    currentRoute: '/admin/settings',
                    child: const AdminSettingsScreen(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class MainShell extends StatefulWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  DateTime? _lastBackPress;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeInternships();
    });
  }

  void _initializeInternships() {
    final authProvider = context.read<AuthProvider>();
    final internshipProvider = context.read<InternshipProvider>();
    final userId = authProvider.user?.uid;

    if (userId != null) {
      internshipProvider.initialize(userId);
    }
  }

  void reinitialize() {
    _initializeInternships();
  }

  Future<bool> _onWillPop() async {
    final now = DateTime.now();
    if (_lastBackPress != null &&
        now.difference(_lastBackPress!) < const Duration(seconds: 2)) {
      return true;
    }
    _lastBackPress = now;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tap again to exit'),
          duration: Duration(seconds: 2),
        ),
      );
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isAdmin = authProvider.isAdmin;
    final location = GoRouterState.of(context).matchedLocation;

    if (isAdmin && location.startsWith('/admin')) {
      return Scaffold(
        body: widget.child,
        drawer: _buildAdminDrawer(context),
        appBar: AppBar(
          title: Text(_getAdminTitle(location)),
          backgroundColor: const Color(0xFF1F3864),
          foregroundColor: Colors.white,
          elevation: 0,
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        body: widget.child,
        bottomNavigationBar: _buildBottomNavBar(context, isAdmin),
      ),
    );
  }

  String _getAdminTitle(String location) {
    if (location.startsWith('/admin/internships')) return 'Student Internships';
    if (location.startsWith('/admin/students')) return 'Manage Students';
    if (location.startsWith('/admin/board')) return 'Internship Board';
    if (location.startsWith('/admin/statistics')) return 'Statistics';
    if (location.startsWith('/admin/settings')) return 'Settings';
    return 'Admin Dashboard';
  }

  Widget _buildAdminDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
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
                  context.watch<AuthProvider>().user?.displayName ?? 'Admin',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  context.watch<AuthProvider>().user?.email ?? '',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            selected: GoRouterState.of(context).matchedLocation == '/admin',
            onTap: () => context.go('/admin'),
          ),
          ListTile(
            leading: const Icon(Icons.work),
            title: const Text('Manage Internships'),
            selected: GoRouterState.of(
              context,
            ).matchedLocation.startsWith('/admin/internships'),
            onTap: () => context.go('/admin/internships'),
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Manage Students'),
            selected: GoRouterState.of(
              context,
            ).matchedLocation.startsWith('/admin/students'),
            onTap: () => context.go('/admin/students'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () async {
              context.read<InternshipProvider>().reset();
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context, bool isAdmin) {
    if (isAdmin) return const SizedBox.shrink();

    final location = GoRouterState.of(context).matchedLocation;

    int currentIndex = 0;
    if (location.startsWith('/dashboard')) {
      currentIndex = 0;
    } else if (location.startsWith('/internships')) {
      currentIndex = 1;
    } else if (location.startsWith('/board')) {
      currentIndex = 2;
    } else if (location.startsWith('/deadlines')) {
      currentIndex = 3;
    } else if (location.startsWith('/profile')) {
      currentIndex = 4;
    }

    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) {
        switch (index) {
          case 0:
            context.go('/dashboard');
            break;
          case 1:
            context.go('/internships');
            break;
          case 2:
            context.go('/board');
            break;
          case 3:
            context.go('/deadlines');
            break;
          case 4:
            context.go('/profile');
            break;
        }
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        NavigationDestination(
          icon: Icon(Icons.work_outline),
          selectedIcon: Icon(Icons.work),
          label: 'My List',
        ),
        NavigationDestination(
          icon: Icon(Icons.dashboard_customize_outlined),
          selectedIcon: Icon(Icons.dashboard_customize),
          label: 'Board',
        ),
        NavigationDestination(
          icon: Icon(Icons.calendar_today_outlined),
          selectedIcon: Icon(Icons.calendar_today),
          label: 'Deadlines',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }
}
