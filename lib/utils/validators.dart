import 'constants.dart';

class AppValidators {
  AppValidators._();

  // ── Required Field ────────────────────────────────────────────
  static String? required(String? value, [String fieldName = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // ── Username ──────────────────────────────────────────────────
  static String? username(String? value) {
    if (value == null || value.trim().isEmpty) return 'Username is required';
    if (value.trim().length < 3) return 'Username must be at least 3 characters';
    if (value.contains(' ')) return 'Username must not contain spaces';
    return null;
  }

  // ── Password ──────────────────────────────────────────────────
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < AppConstants.minPassLength) {
      return 'Password must be at least ${AppConstants.minPassLength} characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }

  // ── Email ─────────────────────────────────────────────────────
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional
    if (value.contains(' ')) return 'Email must not contain spaces';
    final regex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$');
    if (!regex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? requiredEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    return email(value);
  }

  // ── Phone ─────────────────────────────────────────────────────
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required';
    final digits = value.trim().replaceAll(RegExp(r'\s'), '');
    if (digits.length != AppConstants.phoneLength) {
      return 'Phone must be exactly ${AppConstants.phoneLength} digits';
    }
    if (!RegExp(r'^\d+$').hasMatch(digits)) {
      return 'Phone must contain digits only';
    }
    if (!digits.startsWith('09')) {
      return 'Phone must start with 09';
    }
    return null;
  }

  static String? optionalPhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return phone(value);
  }

  // ── Price / Positive Number ───────────────────────────────────
  static String? positiveNumber(String? value, [String fieldName = 'Value']) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    final number = double.tryParse(value.trim());
    if (number == null) return '$fieldName must be a valid number';
    if (number <= 0) return '$fieldName must be a positive number';
    return null;
  }

  static String? price(String? value) => positiveNumber(value, 'Price');

  static String? positiveDays(String? value) {
    if (value == null || value.trim().isEmpty) return 'Duration is required';
    final n = int.tryParse(value.trim());
    if (n == null || n <= 0) return 'Duration must be a positive number of days';
    return null;
  }

  // ── Age ───────────────────────────────────────────────────────
  static String? birthDate(DateTime? date) {
    if (date == null) return null; // optional
    final now = DateTime.now();
    final age = now.year - date.year -
        ((now.month < date.month ||
                (now.month == date.month && now.day < date.day))
            ? 1
            : 0);
    if (date.isAfter(now)) return 'Birth date must be before today';
    if (age < AppConstants.minAge) {
      return 'Member must be at least ${AppConstants.minAge} years old';
    }
    return null;
    }

  // ── Dates ─────────────────────────────────────────────────────
  static String? joinDate(DateTime? date) {
    if (date == null) return 'Join date is required';
    if (date.isAfter(DateTime.now())) {
      return 'Join date cannot be in the future';
    }
    return null;
  }

  static String? endDate(DateTime? startDate, DateTime? endDate) {
    if (endDate == null) return 'End date is required';
    if (startDate != null && !endDate.isAfter(startDate)) {
      return 'End date must be after start date';
    }
    return null;
  }

  // ── Membership Number ─────────────────────────────────────────
  static String? membershipNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Membership number is required';
    }
    return null;
  }

  // ── Full Name ─────────────────────────────────────────────────
  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Full name is required';
    if (value.trim().length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  // ── Salary ────────────────────────────────────────────────────
  static String? salary(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional
    return positiveNumber(value, 'Salary');
  }
}
