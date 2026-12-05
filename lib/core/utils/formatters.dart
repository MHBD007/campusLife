import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:shamsi_date/shamsi_date.dart';

/// Dates are stored as Gregorian [DateTime] and shown as Jalali in Persian.
extension FormatContext on BuildContext {
  bool get isFa => Localizations.localeOf(this).languageCode == 'fa';

  /// Converts Latin digits to Persian digits when the app is in Persian.
  String digits(Object value) {
    final text = value.toString();
    if (!isFa) return text;
    return text.replaceAllMapped(
      RegExp('[0-9]'),
      (m) => String.fromCharCode(0x06F0 + int.parse(m[0]!)),
    );
  }

  /// e.g. "۱۹ آبان" / "Nov 10"
  String shortDate(DateTime date) {
    if (!isFa) return DateFormat.MMMd('en').format(date);
    final j = Jalali.fromDateTime(date);
    return '${digits(j.day)} ${j.formatter.mN}';
  }

  /// e.g. "سه‌شنبه ۱۹ آبان ۱۴۰۵"
  String fullDate(DateTime date) {
    if (!isFa) return DateFormat.yMMMMEEEEd('en').format(date);
    final j = Jalali.fromDateTime(date);
    return '${j.formatter.wN} ${shortDate(date)} ${digits(j.year)}';
  }
}

/// 0 = Saturday ... 6 = Friday.
int persianWeekdayIndex(DateTime date) => (date.weekday + 1) % 7;

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
