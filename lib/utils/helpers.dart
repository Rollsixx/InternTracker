import 'package:intl/intl.dart';

class Helpers {
  static String formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('MMM dd, yyyy').format(date);
  }

  static String formatDateShort(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('MMM dd').format(date);
  }

  static int daysUntil(DateTime? date) {
    if (date == null) return -1;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    return target.difference(today).inDays;
  }

  static String daysUntilText(DateTime? date) {
    final days = daysUntil(date);
    if (days < 0) {
      return 'Overdue by ${-days} day${-days == 1 ? '' : 's'}';
    } else if (days == 0) {
      return 'Today';
    } else if (days == 1) {
      return 'Tomorrow';
    } else {
      return '$days days left';
    }
  }

  static bool isWithinDays(DateTime? date, int days) {
    if (date == null) return false;
    final d = daysUntil(date);
    return d >= 0 && d <= days;
  }

  static bool isOverdue(DateTime? date) {
    return daysUntil(date) < 0;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }
}
