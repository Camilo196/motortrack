import 'package:intl/intl.dart';

class CurrencyUtils {
  static final _fmt = NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);
  static String format(double value) => _fmt.format(value);
  static String formatCompact(double value) {
    if (value >= 1000000) return '\$${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '\$${(value / 1000).toStringAsFixed(0)}k';
    return format(value);
  }
}

class DateUtils2 {
  static final _dateFmt = DateFormat('dd MMM yyyy', 'es_CO');
  static final _monthFmt = DateFormat('MMMM yyyy', 'es_CO');
  static String formatDate(DateTime d) => _dateFmt.format(d);
  static String formatMonth(DateTime d) => _monthFmt.format(d);
  static String timeAgo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inDays > 30) return 'hace ${(diff.inDays / 30).floor()} meses';
    if (diff.inDays > 0) return 'hace ${diff.inDays} días';
    if (diff.inHours > 0) return 'hace ${diff.inHours} horas';
    return 'hace un momento';
  }
}
