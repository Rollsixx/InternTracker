import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/internship_item.dart';
import '../../providers/auth_provider.dart';
import '../../providers/internship_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/internship_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/shimmer_loading.dart';

class InternshipsScreen extends StatefulWidget {
  const InternshipsScreen({super.key});

  @override
  State<InternshipsScreen> createState() => _InternshipsScreenState();
}

class _InternshipsScreenState extends State<InternshipsScreen> {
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
        title: const Text(AppStrings.internships),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        elevation: 0,
      ),
      body: Consumer<InternshipProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingLarge,
                  vertical: AppDimensions.paddingMedium,
                ),
                child: Row(
                  children: [
                    _buildFilterChip(
                      label: 'All',
                      isSelected: provider.currentFilter == null,
                      onSelected: () => provider.setFilter(null),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label: 'Tracked',
                      isSelected: provider.currentFilter == 'tracked',
                      onSelected: () => provider.setFilter('tracked'),
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label: 'Saved',
                      isSelected: provider.currentFilter == 'saved',
                      onSelected: () => provider.setFilter('saved'),
                      color: AppColors.statusInterview,
                    ),
                    const SizedBox(width: 8),
                    ...AppStatus.all.map(
                      (status) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildFilterChip(
                          label: AppStatus.getDisplayName(status),
                          isSelected: provider.currentFilter == status,
                          color: AppStatus.getColor(status),
                          onSelected: () => provider.setFilter(status),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildInternshipList(provider)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInternshipList(InternshipProvider provider) {
    if (provider.isLoading && provider.allItems.isEmpty) {
      return const SkeletonList();
    }

    final items = provider.currentFilter == null
        ? provider.allItems
        : provider.currentFilter == 'tracked'
        ? provider.internships
              .map((i) => InternshipItem.fromTracked(i))
              .toList()
        : provider.currentFilter == 'saved'
        ? provider.savedInternships
              .map((i) => InternshipItem.fromSaved(i))
              .toList()
        : provider.filteredItems;

    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.work_off_outlined,
        title: AppStrings.noInternships,
        subtitle: 'Tap the + button to add internships or browse the board',
        actionLabel: 'Browse Board',
        onAction: () => context.go('/board'),
      );
    }

    return RefreshIndicator(
      key: _refreshKey,
      onRefresh: _onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return _buildInternshipItem(item, provider);
        },
      ),
    );
  }

  Widget _buildInternshipItem(
    InternshipItem item,
    InternshipProvider provider,
  ) {
    if (item.isSaved) {
      return _buildSavedItemCard(item, provider);
    }
    return InternshipCard(
      internship: provider.internships.firstWhere((i) => i.id == item.id),
      onTap: () => context.go('/internships/detail/${item.id}'),
    );
  }

  Widget _buildSavedItemCard(InternshipItem item, InternshipProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingMedium),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        side: BorderSide(
          color: AppColors.statusInterview.withAlpha(100),
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: () => _showSavedItemDetails(item),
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
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.statusInterview.withAlpha(25),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'SAVED',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.statusInterview,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.role,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.company,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'open') {
                        _openUrl(item.url);
                      } else if (value == 'remove') {
                        _removeSavedItem(item, provider);
                      } else if (value == 'add') {
                        _addToTracked(item, provider);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'open',
                        child: Row(
                          children: [
                            Icon(Icons.open_in_new, size: 20),
                            SizedBox(width: 8),
                            Text('Open Link'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'add',
                        child: Row(
                          children: [
                            Icon(Icons.add, size: 20),
                            SizedBox(width: 8),
                            Text('Add to My List'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'remove',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: AppColors.error,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Remove',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (item.location != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.location!,
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                        overflow: TextOverflow.ellipsis,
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

  void _showSavedItemDetails(InternshipItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.statusInterview.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'SAVED',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.statusInterview,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                item.role,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.company,
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              if (item.location != null) ...[
                _buildDetailRow(Icons.location_on, item.location!),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 16),
              const Text(
                'Description',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                item.notes.isNotEmpty ? item.notes : 'No description available',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      label: const Text('Close'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _addToTracked(item, context.read<InternshipProvider>());
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Track'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _openUrl(item.url);
                  },
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Apply Now'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.statusOffer,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
          ),
        ),
      ],
    );
  }

  void _openUrl(String? url) async {
    if (url == null) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _removeSavedItem(
    InternshipItem item,
    InternshipProvider provider,
  ) async {
    final userId = context.read<AuthProvider>().user?.uid;
    if (userId == null) return;

    await provider.removeSavedInternship(userId, item.externalId ?? item.id);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Removed from saved'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _addToTracked(InternshipItem item, InternshipProvider provider) async {
    final userId = context.read<AuthProvider>().user?.uid;
    if (userId == null) return;

    final success = await provider.addInternship(
      userId: userId,
      company: item.company,
      role: item.role,
      location: item.location,
      status: 'wishlist',
      url: item.url,
      notes: item.notes,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Added to your list!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    Color? color,
    required VoidCallback onSelected,
  }) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: color?.withAlpha(50) ?? AppColors.primary.withAlpha(50),
      checkmarkColor: color ?? AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? (color ?? AppColors.primary) : Colors.grey[700],
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      side: BorderSide(
        color: isSelected ? (color ?? AppColors.primary) : Colors.grey[300]!,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}
