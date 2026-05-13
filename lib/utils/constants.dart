import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1F3864);
  static const Color primaryLight = Color(0xFF2E5A9E);
  static const Color primaryDark = Color(0xFF0F1F3D);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Colors.white;
  static const Color error = Color(0xFFE53935);
  static const Color success = Color(0xFF43A047);

  static const Color statusWishlist = Color(0xFF9E9E9E);
  static const Color statusApplied = Color(0xFF2196F3);
  static const Color statusInterview = Color(0xFFFF9800);
  static const Color statusOffer = Color(0xFF4CAF50);
  static const Color statusRejected = Color(0xFFF44336);

  static const Color deadlineUrgent = Color(0xFFFF5722);
  static const Color deadlineUpcoming = Color(0xFFFF9800);
  static const Color deadlineOverdue = Color(0xFF9E9E9E);
}

class AppStatus {
  static const String wishlist = 'wishlist';
  static const String applied = 'applied';
  static const String interview = 'interview';
  static const String offer = 'offer';
  static const String rejected = 'rejected';

  static const List<String> all = [
    wishlist,
    applied,
    interview,
    offer,
    rejected,
  ];

  static String getDisplayName(String status) {
    switch (status) {
      case wishlist:
        return 'Wishlist';
      case applied:
        return 'Applied';
      case interview:
        return 'Interview';
      case offer:
        return 'Offer';
      case rejected:
        return 'Rejected';
      default:
        return 'Unknown';
    }
  }

  static Color getColor(String status) {
    switch (status) {
      case wishlist:
        return AppColors.statusWishlist;
      case applied:
        return AppColors.statusApplied;
      case interview:
        return AppColors.statusInterview;
      case offer:
        return AppColors.statusOffer;
      case rejected:
        return AppColors.statusRejected;
      default:
        return Colors.grey;
    }
  }
}

class AppStrings {
  static const String appName = 'Intern Track';
  static const String tagline = 'Track Your Internship Journey';

  static const String login = 'Login';
  static const String register = 'Register';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String logout = 'Logout';
  static const String adminCode = 'Admin Code (Optional)';

  static const String dashboard = 'Dashboard';
  static const String internships = 'Internships';
  static const String deadlines = 'Deadlines';
  static const String profile = 'Profile';

  static const String addInternship = 'Add Internship';
  static const String editInternship = 'Edit Internship';
  static const String deleteInternship = 'Delete Internship';

  static const String company = 'Company';
  static const String role = 'Role';
  static const String location = 'Location';
  static const String status = 'Status';
  static const String dateApplied = 'Date Applied';
  static const String deadline = 'Deadline';
  static const String website = 'Website / URL';
  static const String notes = 'Notes';
  static const String contacts = 'Contacts';

  static const String addContact = 'Add Contact';
  static const String editContact = 'Edit Contact';
  static const String deleteContact = 'Delete Contact';
  static const String contactName = 'Name';
  static const String contactRole = 'Role';
  static const String contactEmail = 'Email';
  static const String contactPhone = 'Phone';

  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String confirm = 'Confirm';

  static const String noInternships = 'No internships yet';
  static const String noDeadlines = 'No upcoming deadlines';
  static const String noContacts = 'No contacts added';

  static const String emailRequired = 'Email is required';
  static const String invalidEmail = 'Please enter a valid email';
  static const String passwordRequired = 'Password is required';
  static const String passwordMinLength =
      'Password must be at least 6 characters';
  static const String passwordMismatch = 'Passwords do not match';
  static const String companyRequired = 'Company name is required';
  static const String roleRequired = 'Role is required';
  static const String contactNameRequired = 'Contact name is required';

  static const String loginSuccess = 'Login successful';
  static const String registerSuccess = 'Registration successful';
  static const String internshipAdded = 'Internship added successfully';
  static const String internshipUpdated = 'Internship updated successfully';
  static const String internshipDeleted = 'Internship deleted successfully';
  static const String contactAdded = 'Contact added successfully';
  static const String contactUpdated = 'Contact updated successfully';
  static const String contactDeleted = 'Contact deleted successfully';
  static const String profileUpdated = 'Profile updated successfully';
  static const String invalidAdminCode = 'Invalid admin code';
  static const String displayNameRequired = 'Display name is required';
}

class AppConfig {
  static const String adminSecretCode = 'DORSU_ADMIN';
  static const String rapidApiKey = '628fb5db8fmsh0f075c42a6a2bb7p1e494cjsnaa9e266147a2';
  static const String rapidApiHost = 'internships-api.p.rapidapi.com';
  static const String rapidApiBaseUrl = 'https://internships-api.p.rapidapi.com';
}

class YearLevels {
  static const List<String> all = ['1', '2', '3', '4', '5'];

  static String getDisplayName(String year) {
    return 'Year $year';
  }
}

class AppDimensions {
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 12.0;
  static const double paddingLarge = 16.0;
  static const double paddingXLarge = 24.0;

  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;

  static const double iconSmall = 16.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;
}
