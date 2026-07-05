import 'package:intl/intl.dart';

/// Small helper that turns a raw [DateTime] into text that is pleasant to read.
///
/// Instead of showing "2026-02-14T09:31:05.123", the list shows things like
/// "Just now", "3h ago" or "14 Feb 2026". This is a UX detail that makes the
/// app feel finished. Keeping it in its own utility means every screen formats
/// dates the same way.
class DateFormatter {
  DateFormatter._();

  /// A short, human-friendly description of how long ago [dateTime] was.
  static String relative(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      // Older than a week: show the actual date, e.g. "14 Feb 2026".
      return DateFormat('d MMM yyyy').format(dateTime);
    }
  }

  /// A full, unambiguous timestamp for the note detail screen,
  /// e.g. "14 February 2026 at 09:31".
  static String full(DateTime dateTime) {
    return DateFormat("d MMMM yyyy 'at' HH:mm").format(dateTime);
  }
}
