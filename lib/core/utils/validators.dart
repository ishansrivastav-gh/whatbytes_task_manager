/// Form validators. Each returns an error message, or null when valid.
class Validators {
  Validators._();

  static final RegExp _emailRegex =
      RegExp(r'^[\w.+\-]+@([\w\-]+\.)+[\w\-]{2,}$');

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(text)) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Password is required';
    if (text.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'Please confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Name is required';
    if (text.length < 2) return 'Name is too short';
    return null;
  }

  static String? taskTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Title is required';
    if (text.length > 100) return 'Title must be 100 characters or less';
    return null;
  }

  static String? taskDescription(String? value) {
    if ((value?.trim().length ?? 0) > 500) {
      return 'Description must be 500 characters or less';
    }
    return null;
  }
}
