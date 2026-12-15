/// Calendar helpers. Storage is UTC; display uses the device time zone.
/// Weeks start on Monday.
library;

/// Date part only, in the same zone as [value].
DateTime dateOnly(DateTime value) => value.isUtc
    ? DateTime.utc(value.year, value.month, value.day)
    : DateTime(value.year, value.month, value.day);

/// Monday of the week containing [value].
DateTime startOfWeek(DateTime value) {
  final day = dateOnly(value);
  final offset = day.weekday - DateTime.monday;
  return day.isUtc
      ? DateTime.utc(day.year, day.month, day.day - offset)
      : DateTime(day.year, day.month, day.day - offset);
}

/// Days left in [value]'s month, counting [value] itself (Safe-to-Spend).
int daysLeftInMonthInclusive(DateTime value) {
  final lastDay = DateTime.utc(value.year, value.month + 1, 0).day;
  return lastDay - value.day + 1;
}

/// Converts a moment to UTC for storage.
DateTime toStorage(DateTime value) => value.toUtc();

/// Converts a stored UTC moment to the device's local time for display.
DateTime fromStorage(DateTime value) => value.toLocal();
