String dateLabel(DateTime date, {bool withTime = false}) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  String label;
  if (day == today) {
    label = 'Today';
  } else if (day == today.subtract(const Duration(days: 1))) {
    label = 'Yesterday';
  } else {
    label = '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
  if (!withTime) return label;
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '$label · $hour:$minute $period';
}

String weekdayShort(int weekday) => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][weekday - 1];
