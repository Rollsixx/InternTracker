import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/board_internship.dart';
import '../../models/expertise_category.dart';
import '../../providers/auth_provider.dart';
import '../../providers/internship_provider.dart';
import '../../services/board_internship_service.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/empty_state.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _refreshKey = GlobalKey<RefreshIndicatorState>();

  Future<void> _onRefresh() async {
    final completer = Completer<void>();
    context.read<InternshipProvider>().refresh().then((_) => completer.complete());
    await completer.future.timeout(const Duration(seconds: 10));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(AppStrings.dashboard),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      body: Consumer<InternshipProvider>(
        builder: (context, provider, child) {
          final statusCounts = provider.statusCounts;
          final nextDeadline = provider.nextDeadline;
          final recentApplication = provider.mostRecentApplication;

          return RefreshIndicator(
            key: _refreshKey,
            onRefresh: _onRefresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppDimensions.paddingLarge),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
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
                      child: StatCard(
                        title: 'Total',
                        value: '${statusCounts['total'] ?? 0}',
                        color: AppColors.primary,
                        icon: Icons.work,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: 'Wishlist',
                        value: '${statusCounts['wishlist'] ?? 0}',
                        color: AppColors.statusWishlist,
                        icon: Icons.bookmark_outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Applied',
                        value: '${statusCounts['applied'] ?? 0}',
                        color: AppColors.statusApplied,
                        icon: Icons.send,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: 'Interview',
                        value: '${statusCounts['interview'] ?? 0}',
                        color: AppColors.statusInterview,
                        icon: Icons.people_outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Offer',
                        value: '${statusCounts['offer'] ?? 0}',
                        color: AppColors.statusOffer,
                        icon: Icons.celebration,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: 'Rejected',
                        value: '${statusCounts['rejected'] ?? 0}',
                        color: AppColors.statusRejected,
                        icon: Icons.cancel_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if ((statusCounts['total'] ?? 0) > 0) ...[
                  Text(
                    'Status Distribution',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(height: 220, child: _buildPieChart(statusCounts)),
                  const SizedBox(height: 8),
                  _buildPieChartLegend(statusCounts),
                  const SizedBox(height: 24),
                ],
                _buildRecommendedSection(),
                if (nextDeadline != null) ...[
                  Text(
                    'Next Deadline',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDeadlineCard(nextDeadline),
                  const SizedBox(height: 24),
                ],
                if (recentApplication != null) ...[
                  Text(
                    'Most Recent Application',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildRecentApplicationCard(recentApplication),
                ],
                if ((statusCounts['total'] ?? 0) == 0)
                  const Padding(
                    padding: EdgeInsets.only(top: 32),
                    child: EmptyState(
                      icon: Icons.work_off_outlined,
                      title: 'No internships yet',
                      subtitle: 'Add your first internship to get started',
                    ),
                  ),
              ],
            ),
          ),
        );
        },
      ),
    );
  }

  Widget _buildRecommendedSection() {
    final authProvider = context.watch<AuthProvider>();
    final userData = authProvider.userData;
    final expertiseStr = userData?['expertise'] as String?;

    if (expertiseStr == null || expertiseStr.isEmpty) {
      return const SizedBox.shrink();
    }

    final userExpertise = ExpertiseCategory.fromString(expertiseStr);
    if (userExpertise == null) return const SizedBox.shrink();

    final boardService = BoardInternshipService();
    return StreamBuilder<List<BoardInternship>>(
      stream: boardService.getActiveInternships(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final recommended = snapshot.data!.where((i) {
          return i.parsedExpertise == userExpertise;
        }).toList();

        if (recommended.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.recommend, color: AppColors.primary, size: 22),
                const SizedBox(width: 8),
                Text(
                  'Recommended for You',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 160,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: recommended.length > 5 ? 5 : recommended.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final internship = recommended[index];
                  return GestureDetector(
                    onTap: () => context.push('/board'),
                    child: Container(
                      width: 220,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(10),
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium,
                        ),
                        border: Border.all(
                          color: AppColors.primary.withAlpha(40),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                userExpertise.icon,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  internship.role,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            internship.company,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (internship.location != null)
                            Text(
                              internship.location!,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          const Spacer(),
                          Row(
                            children: [
                              const Icon(
                                Icons.open_in_new,
                                size: 12,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'View in Board',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }

  Widget _buildPieChart(Map<String, int> statusCounts) {
    final sections = <PieChartSectionData>[];
    final colors = {
      'wishlist': AppColors.statusWishlist,
      'applied': AppColors.statusApplied,
      'interview': AppColors.statusInterview,
      'offer': AppColors.statusOffer,
      'rejected': AppColors.statusRejected,
    };

    statusCounts.forEach((status, count) {
      if (count > 0 && status != 'total') {
        sections.add(
          PieChartSectionData(
            value: count.toDouble(),
            title: '$count',
            color: colors[status],
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
      }
    });

    return PieChart(
      PieChartData(sections: sections, centerSpaceRadius: 40, sectionsSpace: 2),
    );
  }

  Widget _buildPieChartLegend(Map<String, int> statusCounts) {
    final items = <Widget>[];
    final statuses = {
      'wishlist': ('Wishlist', AppColors.statusWishlist),
      'applied': ('Applied', AppColors.statusApplied),
      'interview': ('Interview', AppColors.statusInterview),
      'offer': ('Offer', AppColors.statusOffer),
      'rejected': ('Rejected', AppColors.statusRejected),
    };

    statuses.forEach((key, value) {
      final count = statusCounts[key] ?? 0;
      if (count > 0) {
        items.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: value.$2,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '${value.$1}: $count',
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
        );
      }
    });

    return Wrap(alignment: WrapAlignment.center, children: items);
  }

  Widget _buildDeadlineCard(dynamic internship) {
    final daysLeft = Helpers.daysUntil(internship.deadline);
    final isUrgent = daysLeft >= 0 && daysLeft <= 3;
    final isOverdue = daysLeft < 0;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: isOverdue
            ? Colors.grey[100]
            : (isUrgent
                  ? AppColors.deadlineUrgent.withAlpha(26)
                  : Colors.white),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: isUrgent ? AppColors.deadlineUrgent : Colors.grey[300]!,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.calendar_today,
            color: isUrgent
                ? AppColors.deadlineUrgent
                : (isOverdue ? Colors.grey : AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  internship.role,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  internship.company,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isOverdue
                  ? Colors.grey
                  : (isUrgent ? AppColors.deadlineUrgent : AppColors.primary),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              _daysUntilText(daysLeft),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentApplicationCard(dynamic internship) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppStatus.getColor(internship.status).withAlpha(26),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              Icons.work_outline,
              color: AppStatus.getColor(internship.status),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  internship.role,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  internship.company,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppStatus.getColor(internship.status),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              AppStatus.getDisplayName(internship.status),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _daysUntilText(int daysLeft) {
    if (daysLeft < 0) {
      return 'Overdue by ${-daysLeft} day${-daysLeft == 1 ? '' : 's'}';
    } else if (daysLeft == 0) {
      return 'Today';
    } else if (daysLeft == 1) {
      return 'Tomorrow';
    } else {
      return '$daysLeft days left';
    }
  }
}
