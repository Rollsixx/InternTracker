import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/internship_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/internship_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/contact_card.dart';

class InternshipDetailScreen extends StatefulWidget {
  final String internshipId;

  const InternshipDetailScreen({super.key, required this.internshipId});

  @override
  State<InternshipDetailScreen> createState() => _InternshipDetailScreenState();
}

class _InternshipDetailScreenState extends State<InternshipDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Internship Details'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Consumer<AuthProvider>(
            builder: (context, auth, child) {
              if (!auth.isAdmin) return const SizedBox.shrink();
              return Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () =>
                        context.go('/internships/edit/${widget.internshipId}'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _showDeleteDialog(context),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer<InternshipProvider>(
        builder: (context, provider, child) {
          final internship = provider.internships.firstWhere(
            (i) => i.id == widget.internshipId,
            orElse: () => InternshipModel(
              id: '',
              userId: '',
              company: '',
              role: '',
              status: '',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );

          if (internship.id.isEmpty) {
            return const Center(child: Text('Internship not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.paddingLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(internship),
                const SizedBox(height: 24),
                _buildDetailsSection(internship),
                if (internship.notes.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _buildNotesSection(internship),
                ],
                const SizedBox(height: 24),
                _buildContactsSection(context, internship),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(InternshipModel internship) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      internship.role,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      internship.company,
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              StatusChip(status: internship.status),
            ],
          ),
          if (internship.location != null &&
              internship.location!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: Colors.grey[500],
                ),
                const SizedBox(width: 4),
                Text(
                  internship.location!,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailsSection(InternshipModel internship) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            icon: Icons.calendar_today_outlined,
            label: AppStrings.dateApplied,
            value: Helpers.formatDate(internship.dateApplied),
          ),
          _buildDetailRow(
            icon: Icons.flag_outlined,
            label: AppStrings.deadline,
            value: Helpers.formatDate(internship.deadline),
            isUrgent:
                internship.deadline != null &&
                Helpers.isWithinDays(internship.deadline, 3),
            isOverdue:
                internship.deadline != null &&
                Helpers.isOverdue(internship.deadline),
          ),
          if (internship.url != null && internship.url!.isNotEmpty)
            _buildDetailRow(
              icon: Icons.link,
              label: AppStrings.website,
              value: internship.url!,
              isLink: true,
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    bool isUrgent = false,
    bool isOverdue = false,
    bool isLink = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[500]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: isOverdue
                        ? Colors.grey
                        : (isUrgent
                              ? AppColors.deadlineUrgent
                              : Colors.black87),
                    decoration: isOverdue ? TextDecoration.lineThrough : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection(InternshipModel internship) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Notes',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            internship.notes,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactsSection(
    BuildContext context,
    InternshipModel internship,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Contacts',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: AppColors.primary,
                ),
                onPressed: () => _showAddContactDialog(context, internship.id),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (internship.contacts.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  AppStrings.noContacts,
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ),
            )
          else
            ...internship.contacts.map(
              (contact) => ContactCard(
                contact: contact,
                onEdit: () =>
                    _showEditContactDialog(context, internship.id, contact),
                onDelete: () =>
                    _deleteContact(context, internship.id, contact.id),
              ),
            ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Internship'),
        content: const Text('Are you sure you want to delete this internship?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final provider = context.read<InternshipProvider>();
              final success = await provider.deleteInternship(
                widget.internshipId,
              );
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(AppStrings.internshipDeleted),
                    backgroundColor: AppColors.success,
                  ),
                );
                context.go('/internships');
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }

  void _showAddContactDialog(BuildContext context, String internshipId) {
    final nameController = TextEditingController();
    final roleController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.addContact),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  validator: (v) => Helpers.validateRequired(v, 'Name'),
                  decoration: const InputDecoration(
                    labelText: AppStrings.contactName,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: roleController,
                  decoration: const InputDecoration(
                    labelText: AppStrings.contactRole,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      v?.isNotEmpty == true ? Helpers.validateEmail(v) : null,
                  decoration: const InputDecoration(
                    labelText: AppStrings.contactEmail,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: AppStrings.contactPhone,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final provider = context.read<InternshipProvider>();
                await provider.addContact(
                  internshipId,
                  nameController.text.trim(),
                  roleController.text.trim().isEmpty
                      ? null
                      : roleController.text.trim(),
                  emailController.text.trim().isEmpty
                      ? null
                      : emailController.text.trim(),
                  phoneController.text.trim().isEmpty
                      ? null
                      : phoneController.text.trim(),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(AppStrings.contactAdded),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              }
            },
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
  }

  void _showEditContactDialog(
    BuildContext context,
    String internshipId,
    ContactModel contact,
  ) {
    final nameController = TextEditingController(text: contact.name);
    final roleController = TextEditingController(text: contact.role);
    final emailController = TextEditingController(text: contact.email);
    final phoneController = TextEditingController(text: contact.phone);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.editContact),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  validator: (v) => Helpers.validateRequired(v, 'Name'),
                  decoration: const InputDecoration(
                    labelText: AppStrings.contactName,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: roleController,
                  decoration: const InputDecoration(
                    labelText: AppStrings.contactRole,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      v?.isNotEmpty == true ? Helpers.validateEmail(v) : null,
                  decoration: const InputDecoration(
                    labelText: AppStrings.contactEmail,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: AppStrings.contactPhone,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final provider = context.read<InternshipProvider>();
                await provider.updateContact(
                  internshipId,
                  contact.id,
                  nameController.text.trim(),
                  roleController.text.trim().isEmpty
                      ? null
                      : roleController.text.trim(),
                  emailController.text.trim().isEmpty
                      ? null
                      : emailController.text.trim(),
                  phoneController.text.trim().isEmpty
                      ? null
                      : phoneController.text.trim(),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(AppStrings.contactUpdated),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              }
            },
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
  }

  void _deleteContact(
    BuildContext context,
    String internshipId,
    String contactId,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.deleteContact),
        content: const Text('Are you sure you want to delete this contact?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final provider = context.read<InternshipProvider>();
              await provider.deleteContact(internshipId, contactId);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(AppStrings.contactDeleted),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }
}
