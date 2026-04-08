import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/internship_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/status_chip.dart';

class DeadlinesScreen extends StatefulWidget {
  const DeadlinesScreen({super.key});

  @override
  State<DeadlinesScreen> createState() => _DeadlinesScreenState();
}

class _DeadlinesScreenState extends State<DeadlinesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().user?.uid;
      if (userId != null) {
        context.read<InternshipProvider>().initialize(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.deadlines),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<InternshipProvider>(
        builder: (context, provider, child) {
          final deadlines = provider.deadlineInternships;

          if (deadlines.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.noDeadlines,
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add deadlines to your internships to see them here',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          final now = DateTime.now();
          final urgent = deadlines
              .where(
                (i) =>
                    i.deadline != null &&
                    Helpers.daysUntil(i.deadline) >= 0 &&
                    Helpers.daysUntil(i.deadline) <= 3,
              )
              .toList();

          final upcoming = deadlines
              .where(
                (i) => i.deadline != null && Helpers.daysUntil(i.deadline) > 3,
              )
              .toList();

          final overdue = deadlines
              .where(
                (i) => i.deadline != null && Helpers.daysUntil(i.deadline) < 0,
              )
              .toList();

          return ListView(
            padding: const EdgeInsets.all(AppDimensions.paddingLarge),
            children: [
              if (urgent.isNotEmpty) ...[
                _buildSectionHeader(
                  'Urgent (within 3 days)',
                  AppColors.deadlineUrgent,
                ),
                ...urgent.map((i) => _buildDeadlineItem(i, true, false)),
                const SizedBox(height: 16),
              ],
              if (overdue.isNotEmpty) ...[
                _buildSectionHeader('Overdue', AppColors.deadlineOverdue),
                ...overdue.map((i) => _buildDeadlineItem(i, false, true)),
                const SizedBox(height: 16),
              ],
              if (upcoming.isNotEmpty) ...[
                _buildSectionHeader('Upcoming', AppColors.primary),
                ...upcoming.map((i) => _buildDeadlineItem(i, false, false)),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildDeadlineItem(dynamic internship, bool isUrgent, bool isOverdue) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: isOverdue
            ? Colors.grey[100]
            : (isUrgent
                  ? AppColors.deadlineUrgent.withOpacity(0.05)
                  : Colors.white),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        child: InkWell(
          onTap: () => context.go('/internships/detail/${internship.id}'),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          child: Container(
            padding: const EdgeInsets.all(AppDimensions.paddingLarge),
            decoration: BoxDecoration(
              border: Border.all(
                color: isUrgent
                    ? AppColors.deadlineUrgent
                    : (isOverdue ? Colors.grey[400]! : Colors.grey[300]!),
              ),
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isOverdue
                        ? Colors.grey[300]
                        : (isUrgent
                                  ? AppColors.deadlineUrgent
                                  : AppColors.primary)
                              .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.calendar_today,
                    color: isOverdue
                        ? Colors.grey[600]
                        : (isUrgent
                              ? AppColors.deadlineUrgent
                              : AppColors.primary),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        internship.role,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          decoration: isOverdue
                              ? TextDecoration.lineThrough
                              : null,
                          color: isOverdue ? Colors.grey : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        internship.company,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Helpers.formatDateShort(internship.deadline),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isOverdue
                            ? Colors.grey
                            : (isUrgent
                                  ? AppColors.deadlineUrgent
                                  : Colors.black87),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isOverdue
                            ? Colors.grey
                            : (isUrgent
                                  ? AppColors.deadlineUrgent
                                  : AppColors.primary),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        Helpers.daysUntilText(internship.deadline),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
