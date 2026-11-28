import 'package:intl/intl.dart';

class AppDateFormat {
  AppDateFormat._();

  static final DateFormat _due = DateFormat('EEE, d MMM y • h:mm a');

  /// e.g. "Mon, 30 Nov 2026 • 5:30 PM"
  static String due(DateTime date) => _due.format(date);
}
