enum Priority {
  low('Low'),
  medium('Medium'),
  high('High');

  const Priority(this.label);

  final String label;

  /// Parses the value stored in Firestore; falls back to medium.
  static Priority fromName(String? name) {
    return Priority.values.firstWhere(
      (p) => p.name == name,
      orElse: () => Priority.medium,
    );
  }
}
