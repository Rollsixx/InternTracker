import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_profile_service.dart';
import '../../utils/constants.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _courseController = TextEditingController();
  final _phoneController = TextEditingController();
  final _resumeUrlController = TextEditingController();
  final _userService = UserProfileService();

  String? _selectedYearLevel;
  File? _selectedImage;
  String? _currentAvatarUrl;
  bool _isLoading = false;
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.userData;

    if (user != null) {
      _displayNameController.text = user['displayName'] ?? '';
      _courseController.text = user['course'] ?? '';
      _phoneController.text = user['phone'] ?? '';
      _resumeUrlController.text = user['resumeUrl'] ?? '';
      _selectedYearLevel = user['yearLevel'];
      _currentAvatarUrl = user['avatarUrl'];
    } else {
      _displayNameController.text = authProvider.user?.displayName ?? '';
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _courseController.dispose();
    _phoneController.dispose();
    _resumeUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    setState(() => _isUploadingImage = true);

    try {
      final image = await _userService.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedImage = image;
          _isUploadingImage = false;
        });
      } else {
        setState(() => _isUploadingImage = false);
      }
    } catch (e) {
      setState(() => _isUploadingImage = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              if (_currentAvatarUrl != null || _selectedImage != null)
                ListTile(
                  leading: const Icon(Icons.delete, color: AppColors.error),
                  title: const Text(
                    'Remove Photo',
                    style: TextStyle(color: AppColors.error),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _selectedImage = null;
                      _currentAvatarUrl = null;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final uid = authProvider.user?.uid;

    if (uid == null) {
      setState(() => _isLoading = false);
      return;
    }

    String? avatarUrl = _currentAvatarUrl;

    if (_selectedImage != null) {
      final uploaded = await _userService.uploadProfileImage(uid, _selectedImage!);
      if (uploaded == null) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to upload profile picture'),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
      avatarUrl = uploaded;
    }

    final removeAvatar = _currentAvatarUrl == null && _selectedImage == null;

    final success = await _userService.updateUserProfile(
      uid: uid,
      displayName: _displayNameController.text.trim(),
      course: _courseController.text.trim().isEmpty
          ? null
          : _courseController.text.trim(),
      yearLevel: _selectedYearLevel,
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      resumeUrl: _resumeUrlController.text.trim().isEmpty
          ? null
          : _resumeUrlController.text.trim(),
      avatarUrl: avatarUrl,
      removeAvatar: removeAvatar,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.profileUpdated),
          backgroundColor: AppColors.success,
        ),
      );
      await authProvider.refreshUserData();
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        context.pop();
      }
    } else {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update profile'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveProfile,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Save',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildAvatarSection(),
              const SizedBox(height: 24),
              _buildFormFields(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarSection() {
    return Center(
      child: Stack(
        children: [
          GestureDetector(
            onTap: _showImagePicker,
            child: CircleAvatar(
              radius: 60,
              backgroundColor: AppColors.primary.withAlpha(25),
              backgroundImage: _selectedImage != null
                  ? FileImage(_selectedImage!)
                  : (_currentAvatarUrl != null
                            ? NetworkImage(_currentAvatarUrl!)
                            : null)
                        as ImageProvider?,
              child: _selectedImage == null && _currentAvatarUrl == null
                  ? Icon(Icons.person, size: 60, color: AppColors.primary)
                  : null,
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _showImagePicker,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: _isUploadingImage
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.camera_alt,
                        size: 20,
                        color: Colors.white,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormFields(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Personal Information', theme),
        const SizedBox(height: 12),
        TextFormField(
          controller: _displayNameController,
          textCapitalization: TextCapitalization.words,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return AppStrings.displayNameRequired;
            }
            return null;
          },
          decoration: InputDecoration(
            labelText: 'Full Name',
            prefixIcon: const Icon(Icons.person_outlined),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: 'Phone Number',
            prefixIcon: const Icon(Icons.phone_outlined),
            hintText: 'e.g., 09123456789',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildSectionTitle('Academic Information', theme),
        const SizedBox(height: 12),
        TextFormField(
          controller: _courseController,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: 'Course / Program',
            prefixIcon: const Icon(Icons.school_outlined),
            hintText: 'e.g., BS Computer Science',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _selectedYearLevel,
          decoration: InputDecoration(
            labelText: 'Year Level',
            prefixIcon: const Icon(Icons.calendar_today_outlined),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
          ),
          items: YearLevels.all.map((year) {
            return DropdownMenuItem(
              value: year,
              child: Text(YearLevels.getDisplayName(year)),
            );
          }).toList(),
          onChanged: (value) {
            setState(() => _selectedYearLevel = value);
          },
        ),
        const SizedBox(height: 24),
        _buildSectionTitle('Resume', theme),
        const SizedBox(height: 12),
        TextFormField(
          controller: _resumeUrlController,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            labelText: 'Resume URL',
            prefixIcon: const Icon(Icons.link),
            hintText:
                'Link to your online resume (Google Drive, Dropbox, etc.)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _saveProfile,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Save Changes',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, ThemeData theme) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: theme.textTheme.bodyLarge?.color,
      ),
    );
  }
}
