abstract final class DateFormatter {
  static const List<String> _monthsAr = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String formatFull(DateTime date) {
    return '${date.day} ${_monthsAr[date.month - 1]} ${date.year}';
  }

  static String formatShort(DateTime date) {
    return '${date.day} ${_monthsAr[date.month - 1]}';
  }

  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} د';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} س';
    if (diff.inDays == 1) return 'أمس';
    if (diff.inDays == 2) return 'منذ يومين';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} أيام';
    return formatShort(date);
  }

  static DateTime parseIso(String? value) {
    if (value == null || value.isEmpty) return DateTime.now();
    return DateTime.tryParse(value) ?? DateTime.now();
  }
}
