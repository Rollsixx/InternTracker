import 'package:flutter/material.dart';
import '../../utils/constants.dart';

class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppStatus.getColor(status).withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppStatus.getColor(status).withOpacity(0.5)),
      ),
      child: Text(
        AppStatus.getDisplayName(status),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppStatus.getColor(status),
        ),
      ),
    );
  }
}
