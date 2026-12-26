import 'package:flutter/material.dart';
import 'package:hijri_calendar/data/services/hijri_calendar_service.dart';
import 'package:hijri_calendar/domain/models/hijri_date_info.dart';
import 'package:hijri_calendar/domain/models/islamic_event.dart';
import 'package:hijri_calendar/ui/core/theme/app_theme.dart';
import 'package:hijri_calendar/ui/features/calendar/view_models/calendar_view_model.dart';

/// Interactive RTL Hijri calendar month grid using the unified [AppPalette]
/// tokens (Emerald, Antique Gold, and Pearl Jade).
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.viewModel,
  });

  final CalendarViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = context.palette;
    final days = viewModel.monthDays;
    if (days.isEmpty) return const SizedBox.shrink();

    final weekdays = viewModel.calendarService.orderedWeekdays(
      viewModel.settings.weekStartDay,
    );
    final leadingBlanks =
        (days.first.gregorianDate.weekday - viewModel.settings.weekStartDay + 7) %
            7;
    final totalCells = leadingBlanks + days.length;
    final rowCount = (totalCells / 7).ceil();

    return Column(
      children: [
        // Weekday header row
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: weekdays.map((wd) {
              final isFriday = wd == DateTime.friday;
              return Expanded(
                child: Center(
                  child: Text(
                    HijriCalendarService.weekdayNames[wd] ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isFriday
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        // Calendar weeks
        for (var row = 0; row < rowCount; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: List.generate(7, (col) {
                final cellIndex = row * 7 + col;
                final dayIndex = cellIndex - leadingBlanks;
                if (dayIndex < 0 || dayIndex >= days.length) {
                  return const Expanded(child: SizedBox(height: 58));
                }

                final dayInfo = days[dayIndex];
                final isToday = dayInfo.isSameHijriDate(viewModel.today);
                final isSelected =
                    dayInfo.isSameHijriDate(viewModel.selectedDate);
                final hasIslamicEvent =
                    IslamicEvent.forDate(dayInfo.month, dayInfo.day).isNotEmpty;
                final hasUserNote = viewModel.hasUserEvents(dayInfo);

                return Expanded(
                  child: _DayCell(
                    dayInfo: dayInfo,
                    hijriLabel: viewModel.fmt(dayInfo.day),
                    gregorianLabel: viewModel.fmt(dayInfo.gregorianDate.day),
                    isToday: isToday,
                    isSelected: isSelected,
                    hasIslamicEvent: hasIslamicEvent,
                    hasUserNote: hasUserNote,
                    onTap: () => viewModel.selectDay(dayInfo),
                  ),
                );
              }),
            ),
          ),
        const SizedBox(height: 6),
        // Compact legend strip using unified palette tokens
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 14,
          runSpacing: 6,
          children: [
            _LegendItem(
              color: palette.gold,
              label: 'مناسبة إسلامية',
            ),
            _LegendItem(
              color: palette.whiteDay,
              label: 'أيام البيض (${viewModel.fmt(13)}–${viewModel.fmt(15)})',
              isMoon: true,
            ),
            _LegendItem(
              color: palette.noteDot,
              label: 'ملاحظة خاصة',
            ),
          ],
        ),
        // Clear monthly White Days summary banner with quick jump chips
        _WhiteDaysSummaryStrip(
          viewModel: viewModel,
          days: days,
        ),
      ],
    );
  }
}

class _WhiteDaysSummaryStrip extends StatelessWidget {
  const _WhiteDaysSummaryStrip({
    required this.viewModel,
    required this.days,
  });

  final CalendarViewModel viewModel;
  final List<HijriDateInfo> days;

  @override
  Widget build(BuildContext context) {
    final whiteDays = days.where((d) => d.isWhiteDay).toList();
    if (whiteDays.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final palette = context.palette;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: palette.whiteDayContainer.withValues(alpha: isDark ? 0.75 : 0.7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: palette.whiteDay.withValues(alpha: isDark ? 0.4 : 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.brightness_7_rounded,
                size: 15,
                color: palette.whiteDay,
              ),
              const SizedBox(width: 6),
              Text(
                'أيام البيض لهذا الشهر',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: palette.onWhiteDayContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: whiteDays.map((dayInfo) {
              final isSelected =
                  dayInfo.isSameHijriDate(viewModel.selectedDate);
              final isTashreeq =
                  dayInfo.month == 12 && dayInfo.day == 13;
              final gMonth = HijriCalendarService
                      .gregorianShortMonthNames[dayInfo.gregorianDate.month] ??
                  '';

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => viewModel.selectDay(dayInfo),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.cardTheme.color,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : palette.whiteDay.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${viewModel.fmt(dayInfo.day)} ${dayInfo.monthName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? theme.colorScheme.onPrimary
                                    : palette.onWhiteDayContainer,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              isTashreeq
                                  ? 'تشريق (لا يُصام)'
                                  : '${viewModel.fmt(dayInfo.gregorianDate.day)} $gMonth',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                color: isSelected
                                    ? theme.colorScheme.onPrimary
                                        .withValues(alpha: 0.85)
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.dayInfo,
    required this.hijriLabel,
    required this.gregorianLabel,
    required this.isToday,
    required this.isSelected,
    required this.hasIslamicEvent,
    required this.hasUserNote,
    required this.onTap,
  });

  final HijriDateInfo dayInfo;
  final String hijriLabel;
  final String gregorianLabel;
  final bool isToday;
  final bool isSelected;
  final bool hasIslamicEvent;
  final bool hasUserNote;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final palette = context.palette;

    Color backgroundColor = Colors.transparent;
    Border? border;
    Color textColor = dayInfo.isFriday ? colors.primary : colors.onSurface;
    Color subTextColor = colors.onSurfaceVariant.withValues(alpha: 0.78);

    if (isSelected) {
      backgroundColor = colors.primary;
      textColor = colors.onPrimary;
      subTextColor = colors.onPrimary.withValues(alpha: 0.85);
    } else if (isToday) {
      backgroundColor = colors.primaryContainer;
      border = Border.all(color: colors.primary, width: 1.6);
      textColor = colors.onPrimaryContainer;
      subTextColor = colors.onPrimaryContainer.withValues(alpha: 0.82);
    } else if (hasIslamicEvent) {
      backgroundColor = palette.goldContainer;
      border = Border.all(color: palette.gold.withValues(alpha: 0.55));
      textColor = palette.onGoldContainer;
      subTextColor = palette.onGoldContainer.withValues(alpha: 0.8);
    } else if (dayInfo.isWhiteDay) {
      backgroundColor = palette.whiteDayContainer;
      border = Border.all(
        color: palette.whiteDay.withValues(alpha: 0.72),
        width: 1.4,
      );
      textColor = palette.onWhiteDayContainer;
      subTextColor = palette.whiteDay.withValues(alpha: 0.9);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 58,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(14),
              border: border,
            ),
            child: Stack(
              children: [
                if (dayInfo.isWhiteDay)
                  PositionedDirectional(
                    top: 3,
                    end: 4,
                    child: Icon(
                      Icons.brightness_7_rounded,
                      size: 10,
                      color: isSelected
                          ? colors.onPrimary.withValues(alpha: 0.9)
                          : palette.whiteDay,
                    ),
                  ),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        hijriLabel,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.15,
                          fontWeight: (isSelected ||
                                  isToday ||
                                  hasIslamicEvent ||
                                  dayInfo.isWhiteDay)
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        gregorianLabel,
                        style: TextStyle(
                          fontSize: 10.5,
                          height: 1.1,
                          color: subTextColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      SizedBox(
                        height: 6,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (hasIslamicEvent)
                              _Dot(
                                color: isSelected
                                    ? colors.onPrimary
                                    : palette.gold,
                              ),
                            if (hasIslamicEvent && hasUserNote)
                              const SizedBox(width: 3),
                            if (hasUserNote)
                              _Dot(
                                color: isSelected
                                    ? colors.onPrimary.withValues(alpha: 0.9)
                                    : palette.noteDot,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5.5,
      height: 5.5,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.isMoon = false,
  });

  final Color color;
  final String label;
  final bool isMoon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isMoon)
          Icon(Icons.brightness_7_rounded, size: 13, color: color)
        else
          Container(
            width: 8.5,
            height: 8.5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
          ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: isMoon ? FontWeight.w700 : FontWeight.w500,
                color: isMoon
                    ? color
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
