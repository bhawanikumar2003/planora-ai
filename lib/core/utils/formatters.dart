import 'package:intl/intl.dart';

class AppFormatters {
  static final DateFormat shortDate = DateFormat('d MMM yyyy');
  static final DateFormat longDate = DateFormat('EEEE, d MMM yyyy');

  static String currency(double amount) => 'Rs ${amount.toStringAsFixed(0)}';
}
