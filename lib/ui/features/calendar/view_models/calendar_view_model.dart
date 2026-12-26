import 'package:flutter/material.dart';
import 'package:hijri_calendar/data/repositories/calendar_repository.dart';
import 'package:hijri_calendar/data/services/hijri_calendar_service.dart';
import 'package:hijri_calendar/domain/models/app_settings.dart';
import 'package:hijri_calendar/domain/models/hijri_date_info.dart';
import 'package:hijri_calendar/domain/models/islamic_event.dart';
import 'package:hijri_calendar/domain/models/user_event.dart';

/// Central ChangeNotifier ViewModel coordinating calendar state, settings,
/// Islamic occasions, and locally persisted user notes.
class CalendarViewModel extends ChangeNotifier {
  CalendarViewModel({required CalendarRepository repository})
      : _repository = repository {
    final nowHijri = _repository.today(dayOffset: _settings.dayOffset);
    _today = nowHijri;
    _selectedDate = nowHijri;
    _displayedYear = nowHijri.year;
    _displayedMonth = nowHijri.month;
    _recomputeCalendar();
  }

  final CalendarRepository _repository;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  late HijriDateInfo _today;
  HijriDateInfo get today => _today;

  late HijriDateInfo _selectedDate;
  HijriDateInfo get selectedDate => _selectedDate;

  late int _displayedYear;
  int get displayedYear => _displayedYear;

  late int _displayedMonth;
  int get displayedMonth => _displayedMonth;

  List<HijriDateInfo> _monthDays = const [];
  List<HijriDateInfo> get monthDays => _monthDays;

  List<UpcomingIslamicEvent> _upcomingEvents = const [];
  List<UpcomingIslamicEvent> get upcomingEvents => _upcomingEvents;

  List<UserEvent> _userEvents = [];
  List<UserEvent> get userEvents => List.unmodifiable(_userEvents);

  HijriCalendarService get calendarService => _repository.calendarService;

  String get displayedMonthName =>
      HijriCalendarService.hijriMonthNames[_displayedMonth] ?? '';

  bool get isViewingCurrentMonth =>
      _displayedYear == _today.year && _displayedMonth == _today.month;

  bool get canGoPreviousMonth =>
      !(_displayedYear == HijriCalendarService.minHijriYear &&
          _displayedMonth == 1);

  bool get canGoNextMonth =>
      !(_displayedYear == HijriCalendarService.maxHijriYear &&
          _displayedMonth == 12);

  /// Loads persisted settings and user notes from local storage.
  Future<void> initialize() async {
    if (_isInitialized) return;
    final loadedSettings = await _repository.loadSettings();
    final loadedEvents = await _repository.loadUserEvents();

    _settings = loadedSettings;
    _userEvents = loadedEvents;

    final nowHijri = _repository.today(dayOffset: _settings.dayOffset);
    _today = nowHijri;
    _selectedDate = nowHijri;
    _displayedYear = nowHijri.year;
    _displayedMonth = nowHijri.month;
    _recomputeCalendar();
    _isInitialized = true;
    notifyListeners();
  }

  /// Refreshes today's date (e.g. if the app resumes after midnight).
  void refreshToday() {
    final latestToday = _repository.today(dayOffset: _settings.dayOffset);
    if (!latestToday.isSameHijriDate(_today)) {
      _today = latestToday;
      _recomputeCalendar();
      notifyListeners();
    }
  }

  void selectDay(HijriDateInfo date) {
    _selectedDate = date;
    notifyListeners();
  }

  void goToToday() {
    _today = _repository.today(dayOffset: _settings.dayOffset);
    _selectedDate = _today;
    _displayedYear = _today.year;
    _displayedMonth = _today.month;
    _recomputeCalendar();
    notifyListeners();
  }

  void previousMonth() {
    if (!canGoPreviousMonth) return;
    if (_displayedMonth == 1) {
      _displayedYear -= 1;
      _displayedMonth = 12;
    } else {
      _displayedMonth -= 1;
    }
    _recomputeMonthDays();
    notifyListeners();
  }

  void nextMonth() {
    if (!canGoNextMonth) return;
    if (_displayedMonth == 12) {
      _displayedYear += 1;
      _displayedMonth = 1;
    } else {
      _displayedMonth += 1;
    }
    _recomputeMonthDays();
    notifyListeners();
  }

  void jumpToMonth(int year, int month, {int? day}) {
    _displayedYear = year.clamp(
      HijriCalendarService.minHijriYear,
      HijriCalendarService.maxHijriYear,
    );
    _displayedMonth = month.clamp(1, 12);
    _recomputeMonthDays();
    if (day != null) {
      final targetDay = day.clamp(1, _monthDays.length);
      _selectedDate = _monthDays[targetDay - 1];
    } else if (_monthDays.isNotEmpty) {
      _selectedDate = _monthDays.first;
    }
    notifyListeners();
  }

  void jumpToGregorianDate(DateTime date) {
    final hijri = _repository.fromGregorian(
      date,
      dayOffset: _settings.dayOffset,
    );
    jumpToMonth(hijri.year, hijri.month, day: hijri.day);
  }

  HijriDateInfo convertGregorianToHijri(DateTime date) {
    return _repository.fromGregorian(date, dayOffset: _settings.dayOffset);
  }

  HijriDateInfo convertHijriToGregorian(int year, int month, int day) {
    return _repository.fromHijri(
      year,
      month,
      day,
      dayOffset: _settings.dayOffset,
    );
  }

  int getDaysInHijriMonth(int year, int month) {
    return _repository.getDaysInMonth(year, month);
  }

  int daysFromToday(DateTime target) {
    return _repository.differenceInDays(target, _today.gregorianDate);
  }

  List<IslamicEvent> islamicEventsForDate(HijriDateInfo date) {
    return IslamicEvent.forDate(date.month, date.day);
  }

  List<UserEvent> userEventsForDate(HijriDateInfo date) {
    final key = date.dateKey;
    return _userEvents.where((e) => e.dateKey == key).toList();
  }

  bool hasUserEvents(HijriDateInfo date) {
    final key = date.dateKey;
    return _userEvents.any((e) => e.dateKey == key);
  }

  Future<void> addUserEvent({
    required int hijriYear,
    required int hijriMonth,
    required int hijriDay,
    required String title,
    String notes = '',
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;

    final event = UserEvent(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      hijriYear: hijriYear,
      hijriMonth: hijriMonth,
      hijriDay: hijriDay,
      title: trimmedTitle,
      notes: notes.trim(),
    );

    _userEvents = [..._userEvents, event]..sort((a, b) {
        final cmp = a.dateKey.compareTo(b.dateKey);
        return cmp != 0 ? cmp : a.title.compareTo(b.title);
      });
    notifyListeners();
    await _repository.saveUserEvents(_userEvents);
  }

  Future<void> deleteUserEvent(String id) async {
    _userEvents = _userEvents.where((e) => e.id != id).toList();
    notifyListeners();
    await _repository.saveUserEvents(_userEvents);
  }

  Future<void> clearAllUserEvents() async {
    _userEvents = [];
    notifyListeners();
    await _repository.saveUserEvents(_userEvents);
  }

  Future<void> updateDayOffset(int offset) async {
    final clamped = offset.clamp(-2, 2);
    if (_settings.dayOffset == clamped) return;

    final prevGregorian = _selectedDate.gregorianDate;
    _settings = _settings.copyWith(dayOffset: clamped);
    _today = _repository.today(dayOffset: clamped);
    _selectedDate = _repository.fromGregorian(prevGregorian, dayOffset: clamped);
    _displayedYear = _selectedDate.year;
    _displayedMonth = _selectedDate.month;
    _recomputeCalendar();
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> updateUseArabicNumerals(bool value) async {
    if (_settings.useArabicNumerals == value) return;
    _settings = _settings.copyWith(useArabicNumerals: value);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> updateWeekStartDay(int weekday) async {
    if (_settings.weekStartDay == weekday) return;
    _settings = _settings.copyWith(weekStartDay: weekday);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    if (_settings.themeMode == mode) return;
    _settings = _settings.copyWith(themeMode: mode);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  String fmt(Object value) => calendarService.formatNumber(
        value,
        useArabicNumerals: _settings.useArabicNumerals,
      );

  String fmtGregorian(DateTime date) => calendarService.formatGregorianDate(
        date,
        useArabicNumerals: _settings.useArabicNumerals,
      );

  String fmtRelative(int days) => calendarService.formatRelativeDays(
        days,
        useArabicNumerals: _settings.useArabicNumerals,
      );

  String get displayedGregorianRange =>
      calendarService.formatGregorianRangeForMonth(
        _monthDays,
        useArabicNumerals: _settings.useArabicNumerals,
      );

  void _recomputeCalendar() {
    _recomputeMonthDays();
    _upcomingEvents = _repository.getUpcomingIslamicEvents(
      dayOffset: _settings.dayOffset,
      referenceDate: _today.gregorianDate,
    );
  }

  void _recomputeMonthDays() {
    _monthDays = _repository.getMonthDays(
      _displayedYear,
      _displayedMonth,
      dayOffset: _settings.dayOffset,
    );
  }
}
