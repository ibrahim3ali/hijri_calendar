import 'package:flutter/material.dart';
import 'package:hijri_calendar/data/services/hijri_calendar_service.dart';
import 'package:hijri_calendar/domain/models/hijri_date_info.dart';
import 'package:hijri_calendar/ui/core/theme/app_theme.dart';
import 'package:hijri_calendar/ui/core/widgets/crescent_badge.dart';
import 'package:hijri_calendar/ui/core/widgets/islamic_pattern_bg.dart';
import 'package:hijri_calendar/ui/features/calendar/view_models/calendar_view_model.dart';

/// Bidirectional offline date converter between Hijri and Gregorian calendars.
class ConverterView extends StatefulWidget {
  const ConverterView({
    super.key,
    required this.viewModel,
    required this.onOpenInCalendar,
  });

  final CalendarViewModel viewModel;
  final VoidCallback onOpenInCalendar;

  @override
  State<ConverterView> createState() => _ConverterViewState();
}

class _ConverterViewState extends State<ConverterView> {
  // 0 = Gregorian -> Hijri, 1 = Hijri -> Gregorian
  int _mode = 0;

  late DateTime _gregorianInput;
  late int _hijriYear;
  late int _hijriMonth;
  late int _hijriDay;

  @override
  void initState() {
    super.initState();
    final today = widget.viewModel.today;
    _gregorianInput = today.gregorianDate;
    _hijriYear = today.year;
    _hijriMonth = today.month;
    _hijriDay = today.day;
  }

  Future<void> _pickGregorianDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _gregorianInput,
      firstDate: HijriCalendarService.minGregorianDate,
      lastDate: HijriCalendarService.maxGregorianDate,
      helpText: 'اختر التاريخ الميلادي',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
    );
    if (picked != null) {
      setState(() => _gregorianInput = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final viewModel = widget.viewModel;

    final maxDaysInSelectedMonth =
        viewModel.getDaysInHijriMonth(_hijriYear, _hijriMonth);
    final safeHijriDay = _hijriDay.clamp(1, maxDaysInSelectedMonth);

    final HijriDateInfo result = _mode == 0
        ? viewModel.convertGregorianToHijri(_gregorianInput)
        : viewModel.convertHijriToGregorian(
            _hijriYear,
            _hijriMonth,
            safeHijriDay,
          );
    final diff = viewModel.daysFromToday(result.gregorianDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'محول التاريخ',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(
                    value: 0,
                    icon: Icon(Icons.calendar_month_rounded),
                    label: Text('ميلادي إلى هجري'),
                  ),
                  ButtonSegment(
                    value: 1,
                    icon: Icon(Icons.nights_stay_rounded),
                    label: Text('هجري إلى ميلادي'),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (selection) {
                  setState(() => _mode = selection.first);
                },
              ),
              const SizedBox(height: 16),
              // Input card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: _mode == 0
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'التاريخ الميلادي',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            InkWell(
                              onTap: _pickGregorianDate,
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color:
                                        colors.primary.withValues(alpha: 0.3),
                                  ),
                                  color: colors.primaryContainer
                                      .withValues(alpha: 0.25),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.event_rounded,
                                      color: colors.primary,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        '${viewModel.fmtGregorian(_gregorianInput)} م',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      'تغيير',
                                      style: TextStyle(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'النطاق المدعوم: ${viewModel.fmt(1937)} م – ${viewModel.fmt(2077)} م',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'التاريخ الهجري',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: DropdownButtonFormField<int>(
                                    key: ValueKey(
                                      'day-$_hijriYear-$_hijriMonth-$maxDaysInSelectedMonth',
                                    ),
                                    initialValue: safeHijriDay,
                                    decoration: const InputDecoration(
                                      labelText: 'اليوم',
                                    ),
                                    items: [
                                      for (var d = 1;
                                          d <= maxDaysInSelectedMonth;
                                          d++)
                                        DropdownMenuItem(
                                          value: d,
                                          child: Text(viewModel.fmt(d)),
                                        ),
                                    ],
                                    onChanged: (value) {
                                      if (value != null) {
                                        setState(() => _hijriDay = value);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 4,
                                  child: DropdownButtonFormField<int>(
                                    initialValue: _hijriMonth,
                                    decoration: const InputDecoration(
                                      labelText: 'الشهر',
                                    ),
                                    items: HijriCalendarService
                                        .hijriMonthNames.entries
                                        .map(
                                          (entry) => DropdownMenuItem(
                                            value: entry.key,
                                            child: Text(entry.value),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) {
                                      if (value != null) {
                                        final nextMax =
                                            viewModel.getDaysInHijriMonth(
                                          _hijriYear,
                                          value,
                                        );
                                        setState(() {
                                          _hijriMonth = value;
                                          if (_hijriDay > nextMax) {
                                            _hijriDay = nextMax;
                                          }
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<int>(
                              initialValue: _hijriYear,
                              decoration: const InputDecoration(
                                labelText: 'السنة الهجرية',
                              ),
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
                                  final nextMax = viewModel.getDaysInHijriMonth(
                                    value,
                                    _hijriMonth,
                                  );
                                  setState(() {
                                    _hijriYear = value;
                                    if (_hijriDay > nextMax) {
                                      _hijriDay = nextMax;
                                    }
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 18),
              // Result card
              IslamicPatternBackground(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            _mode == 0
                                ? 'النتيجة بالتاريخ الهجري'
                                : 'النتيجة بالتاريخ الميلادي',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: context.palette.heroGold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          CrescentBadge(
                            day: result.day,
                            monthLength: result.monthLength,
                            size: 42,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        result.weekdayName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: context.palette.heroOnSurfaceMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _mode == 0
                            ? '${viewModel.fmt(result.day)} ${result.monthName} ${viewModel.fmt(result.year)} هـ'
                            : '${viewModel.fmtGregorian(result.gregorianDate)} م',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: context.palette.heroOnSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _mode == 0
                            ? 'الموافق ${viewModel.fmtGregorian(result.gregorianDate)} م'
                            : 'الموافق ${viewModel.fmt(result.day)} ${result.monthName} ${viewModel.fmt(result.year)} هـ',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: context.palette.heroOnSurfaceMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _ResultPill(label: viewModel.fmtRelative(diff)),
                          _ResultPill(label: result.moonPhaseName),
                          _ResultPill(
                            label:
                                'عدد أيام الشهر: ${viewModel.fmt(result.monthLength)}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          viewModel.jumpToMonth(
                            result.year,
                            result.month,
                            day: result.day,
                          );
                          widget.onOpenInCalendar();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: context.palette.heroButtonBackground,
                          foregroundColor: context.palette.heroButtonForeground,
                        ),
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        label: const Text('عرض اليوم في التقويم'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'ملاحظة: يعتمد التحويل على تقويم أم القرى، ويتأثر بإعداد تعديل رؤية الهلال في صفحة الإعدادات.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultPill extends StatelessWidget {
  const _ResultPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
