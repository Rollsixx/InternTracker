import 'package:flutter/material.dart';
import '../../models/internship_model.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import 'status_chip.dart';

class InternshipCard extends StatelessWidget {
  final InternshipModel internship;
  final VoidCallback onTap;

  const InternshipCard({
    super.key,
    required this.internship,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingMedium),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        side: BorderSide(color: Colors.grey[300]!),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          internship.role,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          internship.company,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusChip(status: internship.status),
                ],
              ),
              if (internship.location != null &&
                  internship.location!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      internship.location!,
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ],
              if (internship.deadline != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.flag_outlined,
                      size: 14,
                      color: Helpers.isOverdue(internship.deadline)
                          ? Colors.grey
                          : (Helpers.isWithinDays(internship.deadline, 3)
                                ? AppColors.deadlineUrgent
                                : Colors.grey[500]),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      Helpers.daysUntilText(internship.deadline),
                      style: TextStyle(
                        fontSize: 12,
                        color: Helpers.isOverdue(internship.deadline)
                            ? Colors.grey
                            : (Helpers.isWithinDays(internship.deadline, 3)
                                  ? AppColors.deadlineUrgent
                                  : Colors.grey[500]),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
