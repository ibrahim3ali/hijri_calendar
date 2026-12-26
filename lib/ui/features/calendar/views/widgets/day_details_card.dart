import 'package:flutter/material.dart';
import 'package:hijri_calendar/domain/models/hijri_date_info.dart';
import 'package:hijri_calendar/domain/models/islamic_event.dart';
import 'package:hijri_calendar/ui/core/theme/app_theme.dart';
import 'package:hijri_calendar/ui/core/widgets/crescent_badge.dart';
import 'package:hijri_calendar/ui/features/calendar/view_models/calendar_view_model.dart';

/// Displays complete details for the selected Hijri date including moon phase,
/// Islamic occasions, and locally stored user notes.
class DayDetailsCard extends StatelessWidget {
  const DayDetailsCard({
    super.key,
    required this.viewModel,
    required this.date,
    required this.onAddNote,
  });

  final CalendarViewModel viewModel;
  final HijriDateInfo date;
  final VoidCallback onAddNote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = context.palette;
    final islamicEvents = viewModel.islamicEventsForDate(date);
    final userEvents = viewModel.userEventsForDate(date);
    final diff = viewModel.daysFromToday(date.gregorianDate);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with moon phase and date summary
            Row(
              children: [
                CrescentBadge(
                  day: date.day,
                  monthLength: date.monthLength,
                  size: 46,
                  litColor: palette.gold,
                  shadowColor: colors.primaryContainer,
                  borderColor: palette.gold.withValues(alpha: 0.45),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${date.weekdayName}، ${viewModel.fmt(date.day)} ${date.monthName} ${viewModel.fmt(date.year)} هـ',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${viewModel.fmtGregorian(date.gregorianDate)} م',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: diff == 0
                        ? colors.primaryContainer
                        : palette.whiteDayContainer.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    viewModel.fmtRelative(diff),
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: diff == 0
                          ? colors.onPrimaryContainer
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Phase & white-day tags
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _InfoChip(
                  icon: Icons.nightlight_round,
                  label: date.moonPhaseName,
                  color: colors.primary,
                ),
                if (date.isWhiteDay)
                  _InfoChip(
                    icon: Icons.brightness_7_rounded,
                    label: (date.month == 12 && date.day == 13)
                        ? 'يوم تشريق (لا يُصام)'
                        : 'من الأيام البيض (يُستحب صيامه)',
                    color: (date.month == 12 && date.day == 13)
                        ? palette.gold
                        : palette.whiteDay,
                  ),
                if (date.isFriday)
                  _InfoChip(
                    icon: Icons.mosque_rounded,
                    label: 'يوم الجمعة المبارك',
                    color: colors.primary,
                  ),
              ],
            ),
            // Islamic occasions
            if (islamicEvents.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Text(
                'المناسبات الإسلامية',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.secondary,
                ),
              ),
              const SizedBox(height: 8),
              ...islamicEvents.map(
                (event) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.secondary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _iconForCategory(event.category),
                        color: colors.secondary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              event.description,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 10),
            // User local notes header
            Row(
              children: [
                Text(
                  'ملاحظاتي في هذا اليوم',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onAddNote,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('إضافة ملاحظة'),
                ),
              ],
            ),
            if (userEvents.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  'لا توجد ملاحظات محفوظة لهذا التاريخ.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              )
            else
              ...userEvents.map(
                (event) => Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.event_note_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.title,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (event.notes.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                event.notes,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'حذف الملاحظة',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => viewModel.deleteUserEvent(event.id),
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          size: 19,
                          color: colors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _iconForCategory(IslamicEventCategory category) {
    return switch (category) {
      IslamicEventCategory.major => Icons.celebration_rounded,
      IslamicEventCategory.fasting => Icons.water_drop_outlined,
      IslamicEventCategory.blessedNight => Icons.nights_stay_rounded,
      IslamicEventCategory.holyMonth => Icons.auto_awesome_rounded,
    };
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
