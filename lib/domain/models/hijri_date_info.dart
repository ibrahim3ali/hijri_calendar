/// Immutable representation of a Hijri calendar day mapped to Gregorian.
class HijriDateInfo {
  const HijriDateInfo({
    required this.year,
    required this.month,
    required this.day,
    required this.gregorianDate,
    required this.monthLength,
    required this.monthName,
    required this.weekdayName,
  });

  final int year;
  final int month;
  final int day;
  final DateTime gregorianDate;
  final int monthLength;
  final String monthName;
  final String weekdayName;

  /// Stable string key for storing notes attached to a specific Hijri date.
  String get dateKey =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  /// True for الأيام البيض (13th, 14th, and 15th of each Hijri month).
  bool get isWhiteDay => day == 13 || day == 14 || day == 15;

  /// True for Fridays (يوم الجمعة).
  bool get isFriday => gregorianDate.weekday == DateTime.friday;

  /// True if the date matches the provided [other] Hijri date.
  bool isSameHijriDate(HijriDateInfo other) {
    return year == other.year && month == other.month && day == other.day;
  }

  /// True if the underlying Gregorian date matches [date].
  bool isSameGregorianDay(DateTime date) {
    return gregorianDate.year == date.year &&
        gregorianDate.month == date.month &&
        gregorianDate.day == date.day;
  }

  /// Normalized lunar illumination fraction between 0.0 (new moon) and 1.0.
  double get moonPhaseFraction {
    if (monthLength <= 0) return 0;
    return ((day - 1) / monthLength).clamp(0.0, 1.0);
  }

  /// Arabic label describing the approximate lunar phase for this day.
  String get moonPhaseName {
    if (day <= 2) return 'هلال أول الشهر';
    if (day <= 6) return 'هلال متزايد';
    if (day <= 9) return 'تربيع أول';
    if (day <= 12) return 'أحدب متزايد';
    if (day <= 16) return 'بدر مكتمل';
    if (day <= 20) return 'أحدب متناقص';
    if (day <= 23) return 'تربيع أخير';
    if (day <= 27) return 'هلال متناقص';
    return 'محاق آخر الشهر';
  }
}
