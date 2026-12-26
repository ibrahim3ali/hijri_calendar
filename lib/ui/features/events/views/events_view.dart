import 'package:flutter/material.dart';
import 'package:hijri_calendar/data/services/hijri_calendar_service.dart';
import 'package:hijri_calendar/domain/models/islamic_event.dart';
import 'package:hijri_calendar/ui/features/calendar/view_models/calendar_view_model.dart';
import 'package:hijri_calendar/ui/features/calendar/views/widgets/add_event_sheet.dart';

/// Displays upcoming Islamic occasions with exact countdowns and user's saved
/// local notes, with one-tap jump back to the calendar tab.
class EventsView extends StatefulWidget {
  const EventsView({
    super.key,
    required this.viewModel,
    required this.onJumpToDate,
  });

  final CalendarViewModel viewModel;
  final VoidCallback onJumpToDate;

  @override
  State<EventsView> createState() => _EventsViewState();
}

class _EventsViewState extends State<EventsView> {
  int _selectedSection = 0; // 0 = Islamic events, 1 = Personal notes
  IslamicEventCategory? _categoryFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final viewModel = widget.viewModel;

    final upcoming = viewModel.upcomingEvents.where((item) {
      if (_categoryFilter == null) return true;
      return item.event.category == _categoryFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'المناسبات والملاحظات',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (_selectedSection == 1)
            IconButton(
              tooltip: 'إضافة ملاحظة',
              onPressed: () => showAddEventSheet(
                context: context,
                viewModel: viewModel,
                date: viewModel.selectedDate,
              ),
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    segments: [
                      const ButtonSegment(
                        value: 0,
                        icon: Icon(Icons.auto_awesome_rounded),
                        label: Text('المناسبات الإسلامية'),
                      ),
                      ButtonSegment(
                        value: 1,
                        icon: const Icon(Icons.event_note_rounded),
                        label: Text(
                          'ملاحظاتي (${viewModel.fmt(viewModel.userEvents.length)})',
                        ),
                      ),
                    ],
                    selected: {_selectedSection},
                    onSelectionChanged: (selection) {
                      setState(() => _selectedSection = selection.first);
                    },
                  ),
                ),
              ),
              if (_selectedSection == 0) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'الكل',
                        selected: _categoryFilter == null,
                        onSelected: () =>
                            setState(() => _categoryFilter = null),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'الأعياد والمناسبات',
                        selected: _categoryFilter == IslamicEventCategory.major,
                        onSelected: () => setState(
                          () => _categoryFilter = IslamicEventCategory.major,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'الصيام',
                        selected:
                            _categoryFilter == IslamicEventCategory.fasting,
                        onSelected: () => setState(
                          () => _categoryFilter = IslamicEventCategory.fasting,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'ليالٍ مباركة',
                        selected: _categoryFilter ==
                            IslamicEventCategory.blessedNight,
                        onSelected: () => setState(
                          () => _categoryFilter =
                              IslamicEventCategory.blessedNight,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'مواسم الطاعة',
                        selected:
                            _categoryFilter == IslamicEventCategory.holyMonth,
                        onSelected: () => setState(
                          () =>
                              _categoryFilter = IslamicEventCategory.holyMonth,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: upcoming.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = upcoming[index];
                      final isToday = item.daysFromToday == 0;
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            viewModel.jumpToMonth(
                              item.hijriYear,
                              item.event.month,
                              day: item.event.day,
                            );
                            widget.onJumpToDate();
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Container(
                                  width: 56,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isToday
                                        ? colors.primary
                                        : colors.secondaryContainer
                                            .withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        viewModel.fmt(item.event.day),
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: isToday
                                              ? colors.onPrimary
                                              : colors.onSecondaryContainer,
                                        ),
                                      ),
                                      Text(
                                        item.monthName,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: isToday
                                              ? colors.onPrimary
                                              : colors.onSecondaryContainer,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.event.title,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        item.event.description,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${viewModel.fmt(item.hijriYear)} هـ • ${viewModel.fmtGregorian(item.gregorianDate)} م',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isToday
                                        ? colors.primaryContainer
                                        : colors.surfaceContainerHighest
                                            .withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Text(
                                    viewModel.fmtRelative(item.daysFromToday),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: isToday
                                          ? colors.onPrimaryContainer
                                          : colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ] else
                Expanded(
                  child: viewModel.userEvents.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.bookmark_border_rounded,
                                  size: 56,
                                  color: colors.onSurfaceVariant
                                      .withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'لا توجد ملاحظات محفوظة بعد',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'أضف ملاحظاتك وتذكيراتك على أي يوم هجري للرجوع إليها بسهولة.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                FilledButton.icon(
                                  onPressed: () => showAddEventSheet(
                                    context: context,
                                    viewModel: viewModel,
                                    date: viewModel.selectedDate,
                                  ),
                                  icon: const Icon(Icons.add_rounded),
                                  label: const Text('إضافة ملاحظة جديدة'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: viewModel.userEvents.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final note = viewModel.userEvents[index];
                            final monthName =
                                HijriCalendarService
                                        .hijriMonthNames[note.hijriMonth] ??
                                    '';
                            final mapped = viewModel.convertHijriToGregorian(
                              note.hijriYear,
                              note.hijriMonth,
                              note.hijriDay,
                            );
                            final diff =
                                viewModel.daysFromToday(mapped.gregorianDate);

                            return Card(
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                onTap: () {
                                  viewModel.jumpToMonth(
                                    note.hijriYear,
                                    note.hijriMonth,
                                    day: note.hijriDay,
                                  );
                                  widget.onJumpToDate();
                                },
                                leading: CircleAvatar(
                                  backgroundColor: colors.primaryContainer,
                                  foregroundColor: colors.onPrimaryContainer,
                                  child: Text(
                                    viewModel.fmt(note.hijriDay),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  note.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (note.notes.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(note.notes),
                                    ],
                                    const SizedBox(height: 4),
                                    Text(
                                      '${viewModel.fmt(note.hijriDay)} $monthName ${viewModel.fmt(note.hijriYear)} هـ • ${viewModel.fmtRelative(diff)}',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  tooltip: 'حذف',
                                  onPressed: () =>
                                      viewModel.deleteUserEvent(note.id),
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: colors.error,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}
