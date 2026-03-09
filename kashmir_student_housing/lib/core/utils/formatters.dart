import 'package:intl/intl.dart';

class Formatters {
  const Formatters._();

  static final _inr = NumberFormat.currency(locale: 'en_IN', symbol: 'INR ');

  static String inr(num value) => _inr.format(value);

  static String dateTime(DateTime value) => DateFormat('dd MMM yyyy, hh:mm a').format(value);

  static String distanceMeters(int? meters) {
    if (meters == null) return 'Distance unavailable';
    if (meters < 1000) return '$meters m';
    final km = meters / 1000;
    return '${km.toStringAsFixed(1)} km';
  }
}
