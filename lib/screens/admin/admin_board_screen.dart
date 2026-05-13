import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/board_internship.dart';
import '../../models/expertise_category.dart';
import '../../services/board_internship_service.dart';
import '../../services/internship_analyzer_service.dart';
import '../../services/internship_api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/shimmer_loading.dart';

class AdminBoardScreen extends StatefulWidget {
  const AdminBoardScreen({super.key});

  @override
  State<AdminBoardScreen> createState() => _AdminBoardScreenState();
}

class _AdminBoardScreenState extends State<AdminBoardScreen> {
  final BoardInternshipService _service = BoardInternshipService();
  final InternshipApiService _apiService = InternshipApiService();
  final _refreshKey = GlobalKey<RefreshIndicatorState>();
  int _refreshCounter = 0;
  String _searchQuery = '';
  String? _statusFilter;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.paddingLarge,
                AppDimensions.paddingLarge,
                AppDimensions.paddingSmall,
                AppDimensions.paddingLarge,
              ),
              color: const Color(0xFF1F3864),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search internships...',
                        prefixIcon: const Icon(Icons.search, color: Colors.white70),
                        hintStyle: const TextStyle(color: Colors.white70),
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
                  IconButton(
                    icon: const Icon(Icons.api, color: Colors.white),
                    onPressed: () => _showApiFetchDialog(),
                    tooltip: 'Fetch from API',
                  ),
                ],
              ),
            ),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildStatusFilterChip('All', null),
                  const SizedBox(width: 8),
                  _buildStatusFilterChip('Pending', 'pending'),
                  const SizedBox(width: 8),
                  _buildStatusFilterChip('Active', 'active'),
                  const SizedBox(width: 8),
                  _buildStatusFilterChip('Closed', 'closed'),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<List<BoardInternship>>(
                key: ValueKey('admin_board_$_refreshCounter'),
                stream: _service.getAllInternships(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SkeletonList();
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return EmptyState(
                      icon: Icons.work_off_outlined,
                      title: 'No internships on board',
                      subtitle: 'Tap + to add an internship',
                      actionLabel: 'Add Internship',
                      onAction: _showAddDialog,
                    );
                  }

                  var internships = snapshot.data!;
                  if (_statusFilter != null) {
                    internships = internships.where((i) {
                      return i.status == _statusFilter;
                    }).toList();
                  }
                  if (_searchQuery.isNotEmpty) {
                    internships = internships.where((i) {
                      final role = i.role.toLowerCase();
                      final company = i.company.toLowerCase();
                      final query = _searchQuery.toLowerCase();
                      return role.contains(query) || company.contains(query);
                    }).toList();
                  }

                  if (internships.isEmpty) {
                    return EmptyState(
                      icon: Icons.search_off,
                      title: 'No matching internships',
                      subtitle: 'Try a different search term',
                    );
                  }

                  return RefreshIndicator(
                    key: _refreshKey,
                    onRefresh: () async {
                      setState(() => _refreshCounter++);
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: internships.length,
                      itemBuilder: (context, index) {
                        return _buildInternshipCard(internships[index]);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            onPressed: () => _showAddDialog(),
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildInternshipCard(BoardInternship internship) {
    final isPending = internship.status == 'pending';
    final isActive = internship.status == 'active';

    Color statusColor;
    String statusLabel;
    if (isPending) {
      statusColor = AppColors.deadlineUpcoming;
      statusLabel = 'Pending';
    } else if (isActive) {
      statusColor = AppColors.statusOffer;
      statusLabel = 'Active';
    } else {
      statusColor = Colors.grey;
      statusLabel = 'Closed';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingMedium),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        side: BorderSide(
          color: isPending
              ? AppColors.deadlineUpcoming.withAlpha(100)
              : Colors.grey[300]!,
        ),
      ),
      child: ExpansionTile(
        title: Row(
          children: [
            if (isPending) ...[
              const SizedBox(
                width: 20,
                height: 20,
                child: Icon(Icons.rate_review, size: 18, color: AppColors.deadlineUpcoming),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                internship.role,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        subtitle: Text(internship.company),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: statusColor.withAlpha(25),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            statusLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (internship.location != null)
                  _buildDetailRow(Icons.location_on, internship.location!),
                if (internship.salary != null)
                  _buildDetailRow(Icons.attach_money, internship.salary!),
                if (internship.description != null) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Description',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(internship.description!),
                ],
                if (internship.requirements != null) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Requirements',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(internship.requirements!),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: isPending
                          ? ElevatedButton.icon(
                              onPressed: () => _approveInternship(internship),
                              icon: const Icon(Icons.check_circle),
                              label: const Text('Approve'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.success,
                                foregroundColor: Colors.white,
                              ),
                            )
                          : OutlinedButton.icon(
                              onPressed: () => _toggleStatus(internship),
                              icon: Icon(isActive ? Icons.close : Icons.check),
                              label: Text(isActive ? 'Close' : 'Reopen'),
                            ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showEditDialog(internship),
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => _confirmDelete(internship),
                      icon: const Icon(Icons.delete, color: AppColors.error),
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

  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(color: Colors.grey[700])),
        ],
      ),
    );
  }

  void _showAddDialog() {
    _showFormDialog(null);
  }

  void _showEditDialog(BoardInternship internship) {
    _showFormDialog(internship);
  }

  void _showFormDialog(BoardInternship? internship) {
    final isEditing = internship != null;
    final analyzer = InternshipAnalyzerService();
    final roleController = TextEditingController(text: internship?.role);
    final companyController = TextEditingController(text: internship?.company);
    final locationController = TextEditingController(
      text: internship?.location,
    );
    final salaryController = TextEditingController(text: internship?.salary);
    final descController = TextEditingController(text: internship?.description);
    final reqController = TextEditingController(text: internship?.requirements);
    final urlController = TextEditingController(text: internship?.url);

    ExpertiseCategory? selectedCategory = internship?.parsedExpertise;
    if (!isEditing) {
      final text = '${roleController.text} ${descController.text} ${reqController.text}';
      if (text.trim().isNotEmpty) {
        selectedCategory = analyzer.analyze(
          title: roleController.text,
          description: descController.text,
          requirements: reqController.text,
        );
      }
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          void reanalyze() {
            final category = analyzer.analyze(
              title: roleController.text,
              description: descController.text,
              requirements: reqController.text,
            );
            setState(() => selectedCategory = category);
          }

          return AlertDialog(
            title: Text(isEditing ? 'Edit Internship' : 'Add Internship'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: roleController,
                    decoration: const InputDecoration(labelText: 'Role *'),
                    onChanged: (_) => reanalyze(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: companyController,
                    decoration: const InputDecoration(labelText: 'Company *'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: locationController,
                    decoration: const InputDecoration(labelText: 'Location'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: salaryController,
                    decoration: const InputDecoration(labelText: 'Salary'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: 3,
                    onChanged: (_) => reanalyze(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: reqController,
                    decoration: const InputDecoration(labelText: 'Requirements'),
                    maxLines: 2,
                    onChanged: (_) => reanalyze(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: urlController,
                    decoration: const InputDecoration(labelText: 'Application URL'),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<ExpertiseCategory>(
                    value: selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'Expertise Category',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium,
                        ),
                      ),
                    ),
                    items: ExpertiseCategory.all.map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Row(
                          children: [
                            Icon(cat.icon, size: 18, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(cat.displayName, overflow: TextOverflow.ellipsis),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => selectedCategory = value);
                    },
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
                  if (roleController.text.isEmpty ||
                      companyController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Role and Company are required'),
                      ),
                    );
                    return;
                  }

                  final adminUid = 'admin';

                  if (isEditing) {
                    await _service.updateInternship(
                      internship!.copyWith(
                        role: roleController.text,
                        company: companyController.text,
                        location: locationController.text.isEmpty
                            ? null
                            : locationController.text,
                        salary: salaryController.text.isEmpty
                            ? null
                            : salaryController.text,
                        description: descController.text.isEmpty
                            ? null
                            : descController.text,
                        requirements: reqController.text.isEmpty
                            ? null
                            : reqController.text,
                        url: urlController.text.isEmpty ? null : urlController.text,
                        expertiseCategory: selectedCategory?.jsonValue,
                      ),
                    );
                  } else {
                    await _service.addInternship(
                      role: roleController.text,
                      company: companyController.text,
                      addedBy: adminUid,
                      location: locationController.text.isEmpty
                          ? null
                          : locationController.text,
                      salary: salaryController.text.isEmpty
                          ? null
                          : salaryController.text,
                      description: descController.text.isEmpty
                          ? null
                          : descController.text,
                      requirements: reqController.text.isEmpty
                          ? null
                          : reqController.text,
                      url: urlController.text.isEmpty ? null : urlController.text,
                      expertiseCategory: selectedCategory?.jsonValue,
                    );
                  }

                  if (context.mounted) Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: Text(isEditing ? 'Update' : 'Add'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _toggleStatus(BoardInternship internship) async {
    if (internship.status == 'active') {
      await _service.closeInternship(internship.id);
    } else if (internship.status == 'closed') {
      await _service.reopenInternship(internship.id);
    } else if (internship.status == 'pending') {
      await _service.approveInternship(internship.id);
    }
  }

  Future<void> _approveInternship(BoardInternship internship) async {
    await _service.approveInternship(internship.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Internship approved and published'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Widget _buildStatusFilterChip(String label, String? status) {
    final isSelected = _statusFilter == status;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _statusFilter = status),
      selectedColor: AppColors.primary.withAlpha(40),
      checkmarkColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : Colors.grey[700],
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      side: BorderSide(
        color: isSelected ? AppColors.primary : Colors.grey[300]!,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  void _confirmDelete(BoardInternship internship) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Internship'),
        content: Text('Are you sure you want to delete "${internship.role}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await _service.deleteInternship(internship.id);
              if (context.mounted) Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showApiFetchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fetch Internships from API'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Search for internships from JSearch API and add them to the board.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.work),
              title: const Text('Search Internships'),
              subtitle: const Text('Search for internship positions'),
              onTap: () {
                Navigator.pop(context);
                _fetchFromApi();
              },
            ),
            ListTile(
              leading: const Icon(Icons.home_work),
              title: const Text('Remote Internships'),
              subtitle: const Text('Search for remote internships'),
              onTap: () {
                Navigator.pop(context);
                _fetchFromApi();
              },
            ),
            ListTile(
              leading: const Icon(Icons.computer),
              title: const Text('Tech Internships'),
              subtitle: const Text('Search for tech internships'),
              onTap: () {
                Navigator.pop(context);
                _fetchFromApi();
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.upload_file),
              title: const Text('Add Sample Internships'),
              subtitle: const Text('Add sample data for testing'),
              onTap: () {
                Navigator.pop(context);
                _addSampleInternships();
              },
            ),
          ],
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

  void _fetchFromApi({String? location, int page = 1}) async {
    setState(() => _isLoading = true);

    final jobs = await _apiService.fetchInternships(page: page);

    if (jobs.isEmpty) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No internships found. Check your API subscription or try again.',
            ),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Jobs to Board'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Found ${jobs.length} jobs'),
            const SizedBox(height: 8),
            const Text(
              'Do you want to add all these jobs to the internship board?',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _isLoading = false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final added = await _apiService.addMultipleJobsToBoard(jobs);
              setState(() => _isLoading = false);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Added $added internships to board')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Add All'),
          ),
        ],
      ),
    );
  }

  void _addSampleInternships() async {
    setState(() => _isLoading = true);

    final sampleInternships = [
      {
        'role': 'Software Engineering Intern',
        'company': 'Tech Corp',
        'location': 'San Francisco, CA, USA',
        'description': 'Join our engineering team to build amazing products.',
        'requirements': 'Knowledge of Java, Python, or C++',
        'salary': '\$25-35/hour',
        'url': 'https://example.com/apply',
      },
      {
        'role': 'Data Science Intern',
        'company': 'Data Solutions Inc',
        'location': 'Remote',
        'description': 'Work with large datasets and ML models.',
        'requirements': 'Python, SQL, Machine Learning',
        'salary': '\$30-40/hour',
        'url': 'https://example.com/apply',
      },
      {
        'role': 'Product Management Intern',
        'company': 'Innovate Tech',
        'location': 'New York, NY, USA',
        'description': 'Assist in product development and strategy.',
        'requirements': 'Strong communication skills',
        'salary': '\$20-30/hour',
        'url': 'https://example.com/apply',
      },
      {
        'role': 'UX Design Intern',
        'company': 'Creative Studios',
        'location': 'Los Angeles, CA, USA',
        'description': 'Design user-friendly interfaces.',
        'requirements': 'Figma, Sketch, Adobe XD',
        'salary': '\$22-28/hour',
        'url': 'https://example.com/apply',
      },
      {
        'role': 'Marketing Intern',
        'company': 'Growth Brands',
        'location': 'Chicago, IL, USA',
        'description': 'Assist with digital marketing campaigns.',
        'requirements': 'Social media, Google Analytics',
        'salary': '\$18-25/hour',
        'url': 'https://example.com/apply',
      },
      {
        'role': 'Cybersecurity Intern',
        'company': 'SecureNet',
        'location': 'Austin, TX, USA',
        'description': 'Help protect company systems and data.',
        'requirements': 'Network security basics',
        'salary': '\$28-35/hour',
        'url': 'https://example.com/apply',
      },
    ];

    int added = 0;
    for (final internship in sampleInternships) {
      await _apiService.addJobToBoard(internship);
      added++;
    }

    setState(() => _isLoading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added $added sample internships to board'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }
}
