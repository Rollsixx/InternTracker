import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/expertise_category.dart';
import '../../utils/constants.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/shimmer_loading.dart';

class AdminInternshipsScreen extends StatefulWidget {
  const AdminInternshipsScreen({super.key});

  @override
  State<AdminInternshipsScreen> createState() => _AdminInternshipsScreenState();
}

class _AdminInternshipsScreenState extends State<AdminInternshipsScreen> {
  final _refreshKey = GlobalKey<RefreshIndicatorState>();
  int _refreshCounter = 0;
  String? _selectedStatus;
  String _searchQuery = '';
  Future<QuerySnapshot>? _internshipsFuture;

  @override
  void initState() {
    super.initState();
    _internshipsFuture = _getInternships();
  }

  void _reload() {
    setState(() {
      _refreshCounter++;
      _internshipsFuture = _getInternships();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          color: AppColors.primary,
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search internships...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(
                  AppDimensions.radiusMedium,
                ),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
        ),
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              _buildFilterChip('All', null),
              const SizedBox(width: 8),
              _buildFilterChip('Wishlist', 'wishlist'),
              const SizedBox(width: 8),
              _buildFilterChip('Applied', 'applied'),
              const SizedBox(width: 8),
              _buildFilterChip('Interview', 'interview'),
              const SizedBox(width: 8),
              _buildFilterChip('Offer', 'offer'),
              const SizedBox(width: 8),
              _buildFilterChip('Rejected', 'rejected'),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<QuerySnapshot>(
            key: ValueKey('internships_$_refreshCounter'),
            future: _internshipsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SkeletonList();
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return EmptyState(
                  icon: Icons.work_off_outlined,
                  title: 'No internships found',
                  subtitle: 'Students haven\'t added any internships yet',
                );
              }

              var internships = snapshot.data!.docs
                  .map((doc) => doc.data() as Map<String, dynamic>)
                  .where((data) {
                    if (_searchQuery.isEmpty) return true;
                    final role = (data['role'] ?? '')
                        .toString()
                        .toLowerCase();
                    final company = (data['company'] ?? '')
                        .toString()
                        .toLowerCase();
                    return role.contains(_searchQuery.toLowerCase()) ||
                        company.contains(_searchQuery.toLowerCase());
                  })
                  .toList();

              if (internships.isEmpty) {
                return EmptyState(
                  icon: Icons.search_off,
                  title: 'No matching internships',
                  subtitle: 'Try a different search term or filter',
                );
              }

              return RefreshIndicator(
                key: _refreshKey,
                onRefresh: () async => _reload(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: internships.length,
                  itemBuilder: (context, index) {
                    final data = internships[index];
                    return _buildInternshipCard(data);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String? status) {
    final isSelected = _selectedStatus == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => setState(() => _selectedStatus = status),
        selectedColor: AppColors.primary.withOpacity(0.2),
        checkmarkColor: AppColors.primary,
      ),
    );
  }

  Future<QuerySnapshot> _getInternships() async {
    if (_selectedStatus == null) {
      return FirebaseFirestore.instance
          .collection('internships')
          .orderBy('createdAt', descending: true)
          .get();
    } else {
      return FirebaseFirestore.instance
          .collection('internships')
          .where('status', isEqualTo: _selectedStatus)
          .get();
    }
  }

  Widget _buildInternshipCard(Map<String, dynamic> data) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingMedium),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        side: BorderSide(color: Colors.grey[300]!),
      ),
      child: ExpansionTile(
        title: Text(
          data['role'] ?? '',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(data['company'] ?? ''),
        trailing: _buildStatusBadge(data['status']),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow(
                  'Location',
                  data['location'] ?? 'Not specified',
                ),
                _buildDetailRow(
                  'Status',
                  AppStatus.getDisplayName(data['status'] ?? ''),
                ),
                _buildDetailRow('User ID', data['userId'] ?? 'Unknown'),
                _buildDetailRow('Created', _formatDate(data['createdAt'])),
                if (data['deadline'] != null)
                  _buildDetailRow('Deadline', _formatDate(data['deadline'])),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _viewStudent(data['userId']),
                        icon: const Icon(Icons.person),
                        label: const Text('View Student'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _updateStatus(data),
                        icon: const Icon(Icons.edit),
                        label: const Text('Update Status'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String? status) {
    final color = AppStatus.getColor(status ?? '');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        AppStatus.getDisplayName(status ?? ''),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'Not set';
    if (date is Timestamp) {
      return '${date.toDate().day}/${date.toDate().month}/${date.toDate().year}';
    }
    return date.toString();
  }

  void _viewStudent(String? userId) {
    if (userId == null) return;

    showDialog(
      context: context,
      builder: (context) => FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const AlertDialog(
              content: Center(child: CircularProgressIndicator()),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
          final expertise = data['expertise'] as String?;
          final skills = data['skills'] as List<dynamic>?;
          final category = ExpertiseCategory.fromString(expertise);
          return AlertDialog(
            title: const Text('Student Information'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Name', data['displayName'] ?? 'Unknown'),
                _buildDetailRow('Email', data['email'] ?? 'Unknown'),
                _buildDetailRow('Role', data['role'] ?? 'student'),
                _buildDetailRow('Member Since', _formatDate(data['createdAt'])),
                if (category != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(category.icon, size: 16, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(
                        'Expertise: ${category.displayName}',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
                if (skills != null && skills.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Skills:',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: skills.map((s) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(20),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          s.toString(),
                          style: TextStyle(fontSize: 12, color: AppColors.primary),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _updateStatus(Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppStatus.all.map((status) {
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: AppStatus.getColor(status).withOpacity(0.1),
                child: Icon(
                  Icons.circle,
                  color: AppStatus.getColor(status),
                  size: 16,
                ),
              ),
              title: Text(AppStatus.getDisplayName(status)),
              selected: data['status'] == status,
              onTap: () async {
                await FirebaseFirestore.instance
                    .collection('internships')
                    .doc(data['id'])
                    .update({'status': status, 'updatedAt': Timestamp.now()});
                if (context.mounted) Navigator.pop(context);
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
