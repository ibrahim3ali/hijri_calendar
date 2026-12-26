import 'package:hijri/hijri_calendar.dart';
import 'package:hijri_calendar/domain/models/hijri_date_info.dart';

/// Stateless offline Hijri calendar engine backed by the Umm al-Qura tables
/// (years 1356 AH – 1500 AH / ~1937 CE – 2077 CE).
class HijriCalendarService {
  const HijriCalendarService();

  static const int minHijriYear = 1356;
  static const int maxHijriYear = 1500;

  static const Map<int, String> hijriMonthNames = {
    1: 'محرم',
    2: 'صفر',
    3: 'ربيع الأول',
    4: 'ربيع الآخر',
    5: 'جمادى الأولى',
    6: 'جمادى الآخرة',
    7: 'رجب',
    8: 'شعبان',
    9: 'رمضان',
    10: 'شوال',
    11: 'ذو القعدة',
    12: 'ذو الحجة',
  };

  static const Map<int, String> gregorianMonthNames = {
    1: 'يناير',
    2: 'فبراير',
    3: 'مارس',
    4: 'أبريل',
    5: 'مايو',
    6: 'يونيو',
    7: 'يوليو',
    8: 'أغسطس',
    9: 'سبتمبر',
    10: 'أكتوبر',
    11: 'نوفمبر',
    12: 'ديسمبر',
  };

  static const Map<int, String> gregorianShortMonthNames = {
    1: 'يناير',
    2: 'فبر',
    3: 'مارس',
    4: 'أبر',
    5: 'مايو',
    6: 'يونيو',
    7: 'يوليو',
    8: 'أغس',
    9: 'سبت',
    10: 'أكت',
    11: 'نوف',
    12: 'ديسم',
  };

  static const Map<int, String> weekdayNames = {
    DateTime.monday: 'الاثنين',
    DateTime.tuesday: 'الثلاثاء',
    DateTime.wednesday: 'الأربعاء',
    DateTime.thursday: 'الخميس',
    DateTime.friday: 'الجمعة',
    DateTime.saturday: 'السبت',
    DateTime.sunday: 'الأحد',
  };

  static const Map<int, String> weekdayShortNames = {
    DateTime.monday: 'ن',
    DateTime.tuesday: 'ث',
    DateTime.wednesday: 'ر',
    DateTime.thursday: 'خ',
    DateTime.friday: 'ج',
    DateTime.saturday: 'س',
    DateTime.sunday: 'ح',
  };

  static DateTime get minGregorianDate => DateTime(1937, 3, 16);
  static DateTime get maxGregorianDate => DateTime(2077, 11, 14);

  /// Converts Western digits (0-9) to Eastern Arabic-Indic digits (٠-٩)
  /// when [useArabicNumerals] is true.
  String formatNumber(Object value, {bool useArabicNumerals = true}) {
    final text = value.toString();
    if (!useArabicNumerals) return text;
    const western = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const eastern = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var result = text;
    for (var i = 0; i < western.length; i++) {
      result = result.replaceAll(western[i], eastern[i]);
    }
    return result;
  }

  /// Normalizes a [DateTime] to midnight in local calendar components
  /// to avoid DST hour-shift bugs when adding/subtracting days.
  DateTime normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Converts a Gregorian [date] to a [HijriDateInfo], applying [dayOffset]
  /// (`-2` to `+2`) to match local moon-sighting conventions.
  HijriDateInfo fromGregorian(DateTime date, {int dayOffset = 0}) {
    final normalized = normalizeDate(date);
    final shifted = DateTime(
      normalized.year,
      normalized.month,
      normalized.day + dayOffset,
    );

    final h = HijriCalendar.fromDate(shifted);
    return HijriDateInfo(
      year: h.hYear,
      month: h.hMonth,
      day: h.hDay,
      gregorianDate: normalized,
      monthLength: h.lengthOfMonth,
      monthName: hijriMonthNames[h.hMonth] ?? '',
      weekdayName: weekdayNames[normalized.weekday] ?? '',
    );
  }

  /// Converts a Hijri date ([year], [month], [day]) to a [HijriDateInfo],
  /// applying [dayOffset] inversely so conversion round-trips accurately.
  HijriDateInfo fromHijri(
    int year,
    int month,
    int day, {
    int dayOffset = 0,
  }) {
    final clampedYear = year.clamp(minHijriYear, maxHijriYear);
    final clampedMonth = month.clamp(1, 12);
    final maxDays = getDaysInMonth(clampedYear, clampedMonth);
    final clampedDay = day.clamp(1, maxDays);

    final helper = HijriCalendar();
    final rawGreg = helper.hijriToGregorian(
      clampedYear,
      clampedMonth,
      clampedDay,
    );
    final adjustedGreg = DateTime(
      rawGreg.year,
      rawGreg.month,
      rawGreg.day - dayOffset,
    );

    return HijriDateInfo(
      year: clampedYear,
      month: clampedMonth,
      day: clampedDay,
      gregorianDate: adjustedGreg,
      monthLength: maxDays,
      monthName: hijriMonthNames[clampedMonth] ?? '',
      weekdayName: weekdayNames[adjustedGreg.weekday] ?? '',
    );
  }

  /// Returns the number of days (29 or 30) in the specified Hijri month.
  int getDaysInMonth(int year, int month) {
    final clampedYear = year.clamp(minHijriYear, maxHijriYear);
    final clampedMonth = month.clamp(1, 12);
    return HijriCalendar().getDaysInMonth(clampedYear, clampedMonth);
  }

  /// Builds the full list of [HijriDateInfo] objects for a given Hijri month.
  List<HijriDateInfo> getMonthDays(
    int year,
    int month, {
    int dayOffset = 0,
  }) {
    final clampedYear = year.clamp(minHijriYear, maxHijriYear);
    final clampedMonth = month.clamp(1, 12);
    final length = getDaysInMonth(clampedYear, clampedMonth);
    final firstDayGreg = fromHijri(
      clampedYear,
      clampedMonth,
      1,
      dayOffset: dayOffset,
    ).gregorianDate;
    final monthName = hijriMonthNames[clampedMonth] ?? '';

    return List.generate(length, (index) {
      final greg = DateTime(
        firstDayGreg.year,
        firstDayGreg.month,
        firstDayGreg.day + index,
      );
      return HijriDateInfo(
        year: clampedYear,
        month: clampedMonth,
        day: index + 1,
        gregorianDate: greg,
        monthLength: length,
        monthName: monthName,
        weekdayName: weekdayNames[greg.weekday] ?? '',
      );
    });
  }

  /// Returns ordered weekday numbers starting from [weekStartDay].
  List<int> orderedWeekdays(int weekStartDay) {
    return List.generate(7, (i) => ((weekStartDay - 1 + i) % 7) + 1);
  }

  /// Formats a Gregorian date as e.g. `٢٥ ديسمبر ٢٠٢٦`.
  String formatGregorianDate(
    DateTime date, {
    bool useArabicNumerals = true,
  }) {
    final d = formatNumber(date.day, useArabicNumerals: useArabicNumerals);
    final m = gregorianMonthNames[date.month] ?? '';
    final y = formatNumber(date.year, useArabicNumerals: useArabicNumerals);
    return '$d $m $y';
  }

  /// Formats a short Gregorian range for a Hijri month, e.g. `ديسمبر ٢٠٢٦ - يناير ٢٠٢٧`.
  String formatGregorianRangeForMonth(
    List<HijriDateInfo> days, {
    bool useArabicNumerals = true,
  }) {
    if (days.isEmpty) return '';
    final start = days.first.gregorianDate;
    final end = days.last.gregorianDate;
    final startMonth = gregorianMonthNames[start.month] ?? '';
    final endMonth = gregorianMonthNames[end.month] ?? '';
    final startYear = formatNumber(start.year, useArabicNumerals: useArabicNumerals);
    final endYear = formatNumber(end.year, useArabicNumerals: useArabicNumerals);

    if (start.year == end.year && start.month == end.month) {
      return '$startMonth $startYear م';
    }
    if (start.year == end.year) {
      return '$startMonth - $endMonth $startYear م';
    }
    return '$startMonth $startYear - $endMonth $endYear م';
  }

  /// Returns a compact Arabic relative day label (e.g. `اليوم`, `بعد ٥ أيام`, `منذ ٣ أيام`).
  String formatRelativeDays(
    int daysFromToday, {
    bool useArabicNumerals = true,
  }) {
    if (daysFromToday == 0) return 'اليوم';
    if (daysFromToday == 1) return 'غداً';
    if (daysFromToday == 2) return 'بعد يومين';
    if (daysFromToday == -1) return 'أمس';
    if (daysFromToday == -2) return 'منذ يومين';

    final absDays = daysFromToday.abs();
    final numText = formatNumber(absDays, useArabicNumerals: useArabicNumerals);
    final unit = (absDays >= 3 && absDays <= 10) ? 'أيام' : 'يوماً';
    return daysFromToday > 0 ? 'بعد $numText $unit' : 'منذ $numText $unit';
  }
}
