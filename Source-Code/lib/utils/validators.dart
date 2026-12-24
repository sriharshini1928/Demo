/// Input validation helpers used across auth, request, profile, and comment forms.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  static String? requiredField(String? value, String label) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return '$label is required.';
    return null;
  }

  static String? name(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Full name is required.';
    if (trimmed.length < 2) return 'Name must be at least 2 characters.';
    if (trimmed.length > 60) return 'Name must be 60 characters or fewer.';
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Email address is required.';
    if (!_emailRegex.hasMatch(trimmed)) return 'Enter a valid email address.';
    return null;
  }

  static String? password(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Password is required.';
    if (raw.length < 6) return 'Password must be at least 6 characters.';
    if (!RegExp(r'[A-Za-z]').hasMatch(raw) || !RegExp(r'\d').hasMatch(raw)) {
      return 'Include at least one letter and one number.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'Please confirm your password.';
    if (value != original) return 'Passwords do not match.';
    return null;
  }

  static String? phone(String? value, {bool required = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Phone number is required.' : null;
    }
    final digits = trimmed.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.length < 7 || digits.length > 15) {
      return 'Enter a valid phone number.';
    }
    return null;
  }

  static String? requestTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Request title is required.';
    if (trimmed.length < 5) return 'Title must be at least 5 characters.';
    if (trimmed.length > 80) return 'Title must be 80 characters or fewer.';
    return null;
  }

  static String? requestDescription(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Description is required.';
    if (trimmed.length < 15) {
      return 'Please add at least 15 characters describing the need.';
    }
    if (trimmed.length > 1000) {
      return 'Description must be 1000 characters or fewer.';
    }
    return null;
  }

  static String? locationDetail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Location or landmark is required.';
    if (trimmed.length < 3) return 'Enter a clearer street or landmark.';
    return null;
  }

  static String? comment(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Write a comment before posting.';
    if (trimmed.length > 500) return 'Comment must be 500 characters or fewer.';
    return null;
  }
}
