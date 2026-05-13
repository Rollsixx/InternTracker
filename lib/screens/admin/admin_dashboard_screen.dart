import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../services/notification_center_service.dart';
import '../../models/app_notification.dart' show NotificationType;
import '../../utils/constants.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AuthService _authService = AuthService();
  final NotificationCenterService _notificationService =
      NotificationCenterService();
  int _totalStudents = 0;
  int _totalInternships = 0;
  int _totalBoardPosts = 0;
  int _newStudentsThisMonth = 0;
  int _activeStudentsThisWeek = 0;
  Map<String, int> _statusCounts = {};
  List<int> _monthlyCounts = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final stats = await _authService.getStudentStats();
      final internshipsSnapshot = await FirebaseFirestore.instance
          .collection('internships')
          .get();
      final boardSnapshot = await FirebaseFirestore.instance
          .collection('board_internships')
          .where('status', isEqualTo: 'active')
          .get();

      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);
      final weekStart = now.subtract(Duration(days: now.weekday - 1));

      final studentsSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'student')
          .get();

      int newThisMonth = 0;
      int activeThisWeek = 0;
      for (final doc in studentsSnapshot.docs) {
        final data = doc.data();
        final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
        if (createdAt != null && createdAt.isAfter(monthStart)) {
          newThisMonth++;
        }
      }

      final recentInternships = await FirebaseFirestore.instance
          .collection('internships')
          .where('updatedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(weekStart))
          .get();
      final activeStudentIds = <String>{};
      for (final doc in recentInternships.docs) {
        final uid = doc.data()['userId'] as String?;
        if (uid != null) activeStudentIds.add(uid);
      }
      activeThisWeek = activeStudentIds.length;

      // Chart data: status distribution
      final statuses = <String, int>{};
      for (final status in AppStatus.all) {
        final snap = await FirebaseFirestore.instance
            .collection('internships')
            .where('status', isEqualTo: status)
            .get();
        statuses[status] = snap.docs.length;
      }

      // Chart data: monthly trends (last 6 months)
      final monthlyCounts = <int>[0, 0, 0, 0, 0, 0];
      for (final doc in internshipsSnapshot.docs) {
        final data = doc.data();
        final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
        if (createdAt != null) {
          final monthsAgo = ((now.year * 12 + now.month) -
                  (createdAt.year * 12 + createdAt.month));
          if (monthsAgo >= 0 && monthsAgo < 6) {
            monthlyCounts[5 - monthsAgo]++;
          }
        }
      }

      if (mounted) {
        setState(() {
          _totalStudents = stats['totalStudents'] ?? 0;
          _totalInternships = internshipsSnapshot.docs.length;
          _totalBoardPosts = boardSnapshot.docs.length;
          _newStudentsThisMonth = newThisMonth;
          _activeStudentsThisWeek = activeThisWeek;
          _statusCounts = statuses;
          _monthlyCounts = monthlyCounts;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Failed to load dashboard data. Pull to retry.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_off, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadStats,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadStats,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeCard(),
            const SizedBox(height: 24),
            _buildStatsGrid(),
            const SizedBox(height: 24),
            _buildChartsRow(),
            const SizedBox(height: 24),
            _buildQuickActions(),
            const SizedBox(height: 24),
            _buildRecentActivity(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    final authProvider = context.watch<AuthProvider>();
    final adminName = authProvider.userData?['displayName'] ??
        authProvider.user?.displayName ??
        'Admin';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(50),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(50),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.admin_panel_settings,
              size: 36,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back, $adminName!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  authProvider.user?.email ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withAlpha(200),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Overview',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Students',
                _totalStudents.toString(),
                Icons.school,
                AppColors.statusApplied,
                '/admin/students',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Applications',
                _totalInternships.toString(),
                Icons.work,
                AppColors.primary,
                '/admin/internships',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Board Posts',
                _totalBoardPosts.toString(),
                Icons.dashboard_customize,
                AppColors.statusInterview,
                '/admin/board',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'New This Month',
                _newStudentsThisMonth.toString(),
                Icons.person_add,
                AppColors.statusOffer,
                '/admin/students',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Active This Week',
                _activeStudentsThisWeek.toString(),
                Icons.trending_up,
                AppColors.statusWishlist,
                '/admin/internships',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Engagement',
                _totalStudents > 0
                    ? '${(_activeStudentsThisWeek * 100 ~/ _totalStudents)}%'
                    : '0%',
                Icons.analytics,
                AppColors.statusInterview,
                '/admin/statistics',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
    String route,
  ) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => context.go(route),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withAlpha(25),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartsRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 700;
        final children = [
          Expanded(
            child: _buildApplicationStatusChart(),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: _buildMonthlyTrendChart(),
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isWide)
              Row(children: children)
            else
              ...children,
          ],
        );
      },
    );
  }

  Widget _buildApplicationStatusChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Applications by Status',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Distribution across all statuses',
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: _statusCounts.values.every((c) => c == 0)
                ? Center(
                    child: Text(
                      'No data yet',
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                  )
                : PieChart(
                    PieChartData(
                      sections: _buildPieSections(),
                      centerSpaceRadius: 40,
                      sectionsSpace: 2,
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: _buildPieLegendItems(),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieSections() {
    final colorMap = {
      AppStatus.wishlist: AppColors.statusWishlist,
      AppStatus.applied: AppColors.statusApplied,
      AppStatus.interview: AppColors.statusInterview,
      AppStatus.offer: AppColors.statusOffer,
      AppStatus.rejected: AppColors.statusRejected,
    };
    final sections = <PieChartSectionData>[];
    for (final entry in _statusCounts.entries) {
      if (entry.value > 0) {
        final color = colorMap[entry.key] ?? Colors.grey;
        sections.add(
          PieChartSectionData(
            value: entry.value.toDouble(),
            title: '${entry.value}',
            color: color,
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
      }
    }
    return sections;
  }

  List<Widget> _buildPieLegendItems() {
    final displayMap = <String, String>{
      AppStatus.wishlist: 'Wishlist',
      AppStatus.applied: 'Applied',
      AppStatus.interview: 'Interview',
      AppStatus.offer: 'Offer',
      AppStatus.rejected: 'Rejected',
    };
    final colorMap = {
      AppStatus.wishlist: AppColors.statusWishlist,
      AppStatus.applied: AppColors.statusApplied,
      AppStatus.interview: AppColors.statusInterview,
      AppStatus.offer: AppColors.statusOffer,
      AppStatus.rejected: AppColors.statusRejected,
    };
    return _statusCounts.entries
        .where((e) => e.value > 0)
        .map((entry) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: colorMap[entry.key] ?? Colors.grey,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '${displayMap[entry.key] ?? entry.key} (${entry.value})',
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
              ],
            ))
        .toList();
  }

  Widget _buildMonthlyTrendChart() {
    const monthLabels = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final now = DateTime.now();
    final labels = List.generate(6, (i) {
      final m = now.month - (5 - i);
      final month = ((m % 12) + 12) % 12;
      return monthLabels[month == 0 ? 11 : month - 1];
    });

    final maxVal = _monthlyCounts.reduce((a, b) => a > b ? a : b);
    final maxY = maxVal < 5 ? 5 : maxVal;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Trend',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Applications per month',
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: _monthlyCounts.every((c) => c == 0)
                ? Center(
                    child: Text(
                      'No data yet',
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                  )
                : BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxY.toDouble(),
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              '${labels[group.x.toInt()]}\n${rod.toY.toInt()}',
                              const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx < 0 || idx >= labels.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  labels[idx],
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              );
                            },
                            reservedSize: 22,
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                '${value.toInt()}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[500],
                                ),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: _monthlyCounts.asMap().entries.map((entry) {
                        return BarChartGroupData(
                          x: entry.key,
                          barRods: [
                            BarChartRodData(
                              toY: entry.value.toDouble(),
                              color: AppColors.primary,
                              width: 24,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(4),
                                topRight: Radius.circular(4),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F3864),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                'Manage Internships',
                Icons.work_outline,
                () => context.go('/admin/internships'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                'View Students',
                Icons.people_outline,
                () => context.go('/admin/students'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                'Edit Board',
                Icons.dashboard_customize,
                () => context.go('/admin/board'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                'Send Notification',
                Icons.notifications_active,
                _showSendNotificationDialog,
                color: AppColors.statusInterview,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                'Export Data',
                Icons.download,
                () => context.go('/admin/settings'),
                color: AppColors.statusOffer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                'Pending Review',
                Icons.rate_review,
                () => context.go('/admin/board'),
                color: AppColors.deadlineUrgent,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(
    String label,
    IconData icon,
    VoidCallback onTap, {
    Color color = AppColors.primary,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[200]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 28, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSendNotificationDialog() {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Notification to Students'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'This will send a notification to all registered students.',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: titleController,
                validator: (v) =>
                    v?.isEmpty == true ? 'Title is required' : null,
                decoration: const InputDecoration(
                  labelText: 'Notification Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: bodyController,
                maxLines: 3,
                validator: (v) =>
                    v?.isEmpty == true ? 'Message is required' : null,
                decoration: const InputDecoration(
                  labelText: 'Message',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(context);
              await _sendNotificationToAll(
                titleController.text.trim(),
                bodyController.text.trim(),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  Future<void> _sendNotificationToAll(String title, String body) async {
    final scaffold = ScaffoldMessenger.of(context);
    scaffold.showSnackBar(
      const SnackBar(content: Text('Sending notifications...')),
    );

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'student')
          .get();

      int sent = 0;
      for (final doc in snapshot.docs) {
        final uid = doc.data()['uid'] as String?;
        if (uid == null) continue;
        await _notificationService.addNotification(
          userId: uid,
          title: title,
          body: body,
          type: NotificationType.systemNotification,
        );
        sent++;
      }

      if (mounted) {
        scaffold.hideCurrentSnackBar();
        scaffold.showSnackBar(
          SnackBar(
            content: Text('Notification sent to $sent students'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        scaffold.hideCurrentSnackBar();
        scaffold.showSnackBar(
          SnackBar(
            content: Text('Failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Internships',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F3864),
              ),
            ),
            TextButton(
              onPressed: () => context.go('/admin/internships'),
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('internships')
              .orderBy('createdAt', descending: true)
              .limit(5)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No internships yet',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: snapshot.data!.docs.length,
                separatorBuilder: (_, __) =>
                    Divider(height: 1, color: Colors.grey[200]),
                itemBuilder: (context, index) {
                  final doc = snapshot.data!.docs[index];
                  final data = doc.data() as Map<String, dynamic>;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppStatus.getColor(
                        data['status'] ?? '',
                      ).withAlpha(25),
                      child: Icon(
                        Icons.work,
                        color: AppStatus.getColor(data['status'] ?? ''),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      data['role'] ?? 'Unknown',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(data['company'] ?? ''),
                    trailing: _buildStatusChip(data['status'] ?? ''),
                    onTap: () => context.go('/admin/internships'),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppStatus.getColor(status).withAlpha(25),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        AppStatus.getDisplayName(status),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: AppStatus.getColor(status),
        ),
      ),
    );
  }
}
