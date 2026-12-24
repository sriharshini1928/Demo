/// Date and relative timestamp formatting helpers with no external dependencies.
class DateFormatter {
  DateFormatter._();

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String shortDate(DateTime dt) {
    final local = dt.toLocal();
    return '${local.day.toString().padLeft(2, '0')} ${_months[local.month - 1]} ${local.year}';
  }

  static String shortDateTime(DateTime dt) {
    final local = dt.toLocal();
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final period = local.hour >= 12 ? 'PM' : 'AM';
    final minute = local.minute.toString().padLeft(2, '0');
    return '${shortDate(local)}, $hour12:$minute $period';
  }

  static String relative(DateTime dt, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final diff = reference.difference(dt);

    if (diff.isNegative) {
      final ahead = diff.abs();
      if (ahead.inDays >= 1) return 'in ${ahead.inDays}d';
      if (ahead.inHours >= 1) return 'in ${ahead.inHours}h';
      if (ahead.inMinutes >= 1) return 'in ${ahead.inMinutes}m';
      return 'soon';
    }

    if (diff.inSeconds < 45) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return shortDate(dt);
  }
}
