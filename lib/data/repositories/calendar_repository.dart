import 'package:hijri_calendar/data/services/hijri_calendar_service.dart';
import 'package:hijri_calendar/data/services/local_storage_service.dart';
import 'package:hijri_calendar/domain/models/app_settings.dart';
import 'package:hijri_calendar/domain/models/hijri_date_info.dart';
import 'package:hijri_calendar/domain/models/islamic_event.dart';
import 'package:hijri_calendar/domain/models/user_event.dart';

/// Single source of truth combining offline Hijri calculations, Islamic
/// occasions, user notes, and persisted preferences.
class CalendarRepository {
  CalendarRepository({
    required HijriCalendarService calendarService,
    required LocalStorageService storageService,
  })  : _calendarService = calendarService,
        _storageService = storageService;

  final HijriCalendarService _calendarService;
  final LocalStorageService _storageService;

  HijriCalendarService get calendarService => _calendarService;

  Future<AppSettings> loadSettings() => _storageService.loadSettings();

  Future<void> saveSettings(AppSettings settings) =>
      _storageService.saveSettings(settings);

  Future<List<UserEvent>> loadUserEvents() => _storageService.loadUserEvents();

  Future<void> saveUserEvents(List<UserEvent> events) =>
      _storageService.saveUserEvents(events);

  HijriDateInfo today({required int dayOffset}) {
    return _calendarService.fromGregorian(DateTime.now(), dayOffset: dayOffset);
  }

  HijriDateInfo fromGregorian(DateTime date, {required int dayOffset}) {
    return _calendarService.fromGregorian(date, dayOffset: dayOffset);
  }

  HijriDateInfo fromHijri(
    int year,
    int month,
    int day, {
    required int dayOffset,
  }) {
    return _calendarService.fromHijri(year, month, day, dayOffset: dayOffset);
  }

  List<HijriDateInfo> getMonthDays(
    int year,
    int month, {
    required int dayOffset,
  }) {
    return _calendarService.getMonthDays(year, month, dayOffset: dayOffset);
  }

  int getDaysInMonth(int year, int month) {
    return _calendarService.getDaysInMonth(year, month);
  }

  /// Resolves every Islamic occasion to its next occurrence on or after today.
  List<UpcomingIslamicEvent> getUpcomingIslamicEvents({
    required int dayOffset,
    DateTime? referenceDate,
  }) {
    final now = _calendarService.normalizeDate(referenceDate ?? DateTime.now());
    final todayHijri = _calendarService.fromGregorian(now, dayOffset: dayOffset);

    final results = <UpcomingIslamicEvent>[];
    for (final event in IslamicEvent.all) {
      var candidate = _calendarService.fromHijri(
        todayHijri.year,
        event.month,
        event.day,
        dayOffset: dayOffset,
      );

      var diff = _differenceInCalendarDays(candidate.gregorianDate, now);
      if (diff < 0 && todayHijri.year < HijriCalendarService.maxHijriYear) {
        candidate = _calendarService.fromHijri(
          todayHijri.year + 1,
          event.month,
          event.day,
          dayOffset: dayOffset,
        );
        diff = _differenceInCalendarDays(candidate.gregorianDate, now);
      }

      results.add(
        UpcomingIslamicEvent(
          event: event,
          hijriYear: candidate.year,
          gregorianDate: candidate.gregorianDate,
          daysFromToday: diff,
          monthName: candidate.monthName,
        ),
      );
    }

    results.sort((a, b) => a.daysFromToday.compareTo(b.daysFromToday));
    return results;
  }

  /// Computes exact calendar day difference (`target - base`) immune to DST.
  int differenceInDays(DateTime target, DateTime base) =>
      _differenceInCalendarDays(target, base);

  int _differenceInCalendarDays(DateTime target, DateTime base) {
    final targetUtc = DateTime.utc(target.year, target.month, target.day);
    final baseUtc = DateTime.utc(base.year, base.month, base.day);
    return targetUtc.difference(baseUtc).inDays;
  }
}
