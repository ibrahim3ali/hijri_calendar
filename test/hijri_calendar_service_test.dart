import 'package:flutter_test/flutter_test.dart';
import 'package:hijri_calendar/data/repositories/calendar_repository.dart';
import 'package:hijri_calendar/data/services/hijri_calendar_service.dart';
import 'package:hijri_calendar/data/services/local_storage_service.dart';

void main() {
  const service = HijriCalendarService();

  group('HijriCalendarService', () {
    test('round-trips Gregorian <-> Hijri accurately for all offsets -2..+2', () {
      final sampleDates = [
        DateTime(2024, 3, 11),
        DateTime(2025, 3, 1),
        DateTime(2026, 2, 18),
        DateTime(2026, 12, 25),
        DateTime(2030, 1, 1),
      ];

      for (final offset in [-2, -1, 0, 1, 2]) {
        for (final date in sampleDates) {
          final hijri = service.fromGregorian(date, dayOffset: offset);
          final back = service.fromHijri(
            hijri.year,
            hijri.month,
            hijri.day,
            dayOffset: offset,
          );

          expect(
            back.gregorianDate,
            DateTime(date.year, date.month, date.day),
            reason: 'Failed round-trip for $date with offset $offset',
          );
          expect(
            back.weekdayName,
            HijriCalendarService.weekdayNames[date.weekday],
            reason: 'Weekday must match actual Gregorian date even with offset',
          );
        }
      }
    });

    test('getMonthDays returns valid sequential dates matching month length', () {
      final days = service.getMonthDays(1448, 9, dayOffset: 0);
      expect(days.length, anyOf(29, 30));
      expect(days.first.day, 1);
      expect(days.last.day, days.length);

      for (var i = 1; i < days.length; i++) {
        final prev = days[i - 1].gregorianDate;
        final curr = days[i].gregorianDate;
        expect(
          DateTime.utc(curr.year, curr.month, curr.day)
              .difference(DateTime.utc(prev.year, prev.month, prev.day))
              .inDays,
          1,
        );
      }
    });

    test('formatNumber toggles between Eastern Arabic and Western numerals', () {
      expect(service.formatNumber(1448, useArabicNumerals: true), '١٤٤٨');
      expect(service.formatNumber(1448, useArabicNumerals: false), '1448');
    });

    test('formatRelativeDays formats Arabic labels correctly', () {
      expect(service.formatRelativeDays(0), 'اليوم');
      expect(service.formatRelativeDays(1), 'غداً');
      expect(service.formatRelativeDays(2), 'بعد يومين');
      expect(service.formatRelativeDays(5), 'بعد ٥ أيام');
      expect(service.formatRelativeDays(15), 'بعد ١٥ يوماً');
      expect(service.formatRelativeDays(-1), 'أمس');
      expect(service.formatRelativeDays(-4), 'منذ ٤ أيام');
    });

    test('orderedWeekdays starts from requested weekday', () {
      expect(
        service.orderedWeekdays(DateTime.saturday),
        [
          DateTime.saturday,
          DateTime.sunday,
          DateTime.monday,
          DateTime.tuesday,
          DateTime.wednesday,
          DateTime.thursday,
          DateTime.friday,
        ],
      );
    });
  });

  group('CalendarRepository', () {
    test('getUpcomingIslamicEvents returns sorted non-negative countdowns', () {
      final repo = CalendarRepository(
        calendarService: service,
        storageService: LocalStorageService(),
      );
      final events = repo.getUpcomingIslamicEvents(
        dayOffset: 0,
        referenceDate: DateTime(2026, 12, 25),
      );

      expect(events, isNotEmpty);
      for (var i = 0; i < events.length; i++) {
        expect(events[i].daysFromToday, greaterThanOrEqualTo(0));
        if (i > 0) {
          expect(
            events[i].daysFromToday,
            greaterThanOrEqualTo(events[i - 1].daysFromToday),
          );
        }
      }
    });
  });
}
