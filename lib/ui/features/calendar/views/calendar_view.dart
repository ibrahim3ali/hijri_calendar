import 'package:flutter/material.dart';
import 'package:hijri_calendar/data/services/hijri_calendar_service.dart';
import 'package:hijri_calendar/ui/core/theme/app_theme.dart';
import 'package:hijri_calendar/ui/core/widgets/crescent_badge.dart';
import 'package:hijri_calendar/ui/core/widgets/islamic_pattern_bg.dart';
import 'package:hijri_calendar/ui/features/calendar/view_models/calendar_view_model.dart';
import 'package:hijri_calendar/ui/features/calendar/views/widgets/add_event_sheet.dart';
import 'package:hijri_calendar/ui/features/calendar/views/widgets/day_details_card.dart';
import 'package:hijri_calendar/ui/features/calendar/views/widgets/month_grid.dart';

/// Main Hijri calendar tab featuring today's hero card, interactive month grid,
/// month/year jump picker, and selected day details.
class CalendarView extends StatelessWidget {
  const CalendarView({
    super.key,
    required this.viewModel,
  });

  final CalendarViewModel viewModel;

  Future<void> _showMonthYearPicker(BuildContext context) async {
    var pickedYear = viewModel.displayedYear;
    var pickedMonth = viewModel.displayedMonth;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              title: const Text('الانتقال إلى شهر وسنة'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: pickedMonth,
                    decoration: const InputDecoration(labelText: 'الشهر الهجري'),
                    items: HijriCalendarService.hijriMonthNames.entries
                        .map(
                          (entry) => DropdownMenuItem(
                            value: entry.key,
                            child: Text(
                              '${viewModel.fmt(entry.key)} - ${entry.value}',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() => pickedMonth = value);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int>(
                    initialValue: pickedYear,
                    decoration: const InputDecoration(labelText: 'السنة الهجرية'),
                    items: [
                      for (var y = HijriCalendarService.minHijriYear;
                          y <= HijriCalendarService.maxHijriYear;
                          y++)
                        DropdownMenuItem(
                          value: y,
                          child: Text('${viewModel.fmt(y)} هـ'),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() => pickedYear = value);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('إلغاء'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text('انتقال'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true) {
      viewModel.jumpToMonth(pickedYear, pickedMonth);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final today = viewModel.today;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Today Hero Card
                    IslamicPatternBackground(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!viewModel.isViewingCurrentMonth ||
                                !viewModel.selectedDate.isSameHijriDate(today))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: TextButton.icon(
                                    onPressed: viewModel.goToToday,
                                    style: TextButton.styleFrom(
                                      foregroundColor: context.palette.heroGold,
                                      backgroundColor:
                                          context.palette.heroOnSurface
                                              .withValues(alpha: 0.12),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.today_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('اليوم'),
                                  ),
                                ),
                              ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        today.weekdayName,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          color: context.palette.heroGold,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${viewModel.fmt(today.day)} ${today.monthName} ${viewModel.fmt(today.year)} هـ',
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(
                                          color: context.palette.heroOnSurface,
                                          fontWeight: FontWeight.w800,
                                          height: 1.25,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'الموافق ${viewModel.fmtGregorian(today.gregorianDate)} م',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: context
                                              .palette.heroOnSurfaceMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  children: [
                                    CrescentBadge(
                                      day: today.day,
                                      monthLength: today.monthLength,
                                      size: 56,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      today.moonPhaseName,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        color:
                                            context.palette.heroOnSurfaceMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (viewModel.settings.dayOffset != 0) ...[
                              const SizedBox(height: 12),
                              Text(
                                'تعديل رؤية الهلال النشط: ${viewModel.settings.dayOffset > 0 ? '+' : ''}${viewModel.fmt(viewModel.settings.dayOffset)} يوم',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: context.palette.heroGold,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Calendar Card with Month Navigation + Grid
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  tooltip: 'الشهر السابق',
                                  onPressed: viewModel.canGoPreviousMonth
                                      ? viewModel.previousMonth
                                      : null,
                                  icon: const Icon(Icons.chevron_right_rounded),
                                ),
                                Expanded(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () => _showMonthYearPicker(context),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                '${viewModel.displayedMonthName} ${viewModel.fmt(viewModel.displayedYear)} هـ',
                                                style: theme
                                                    .textTheme.titleMedium
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                  color: colors.onSurface,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Icon(
                                                Icons.arrow_drop_down_rounded,
                                                color: colors.primary,
                                              ),
                                            ],
                                          ),
                                          Text(
                                            viewModel.displayedGregorianRange,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'الشهر التالي',
                                  onPressed: viewModel.canGoNextMonth
                                      ? viewModel.nextMonth
                                      : null,
                                  icon: const Icon(Icons.chevron_left_rounded),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            MonthGrid(viewModel: viewModel),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Selected Day Details & Local Notes
                    DayDetailsCard(
                      viewModel: viewModel,
                      date: viewModel.selectedDate,
                      onAddNote: () => showAddEventSheet(
                        context: context,
                        viewModel: viewModel,
                        date: viewModel.selectedDate,
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
