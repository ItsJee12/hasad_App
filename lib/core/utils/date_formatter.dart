import 'package:intl/intl.dart';

/// تنسيق التواريخ والأرقام بصيغة موحدة للتطبيق.
class DateFormatter {
  DateFormatter._();

  /// تنسيق YYYY-MM-DD للتخزين في قاعدة البيانات المحلية.
  static String toStorageDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// تنسيق عربي مقروء للعرض في الواجهة.
  static String toArabicDisplay(DateTime date) {
    return DateFormat('EEEE، d MMMM yyyy', 'ar').format(date);
  }

  /// تنسيق مختصر للتاريخ في الفترات.
  static String toShortArabic(DateTime date) {
    return DateFormat('d MMM yyyy', 'ar').format(date);
  }

  /// تنسيق عدد الصفحات (إخفاء .0 للأعداد الصحيحة وإظهار .5 للأنصاف).
  static String formatPages(double pages) {
    if (pages == pages.truncateToDouble()) {
      return pages.toInt().toString();
    }
    return pages.toStringAsFixed(1);
  }
}
