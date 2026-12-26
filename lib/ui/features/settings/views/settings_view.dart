import 'package:flutter/material.dart';
import 'package:hijri_calendar/ui/features/calendar/view_models/calendar_view_model.dart';

/// Settings tab for moon-sighting offset, numeral style, week start, theme,
/// offline status info, and local notes management.
class SettingsView extends StatelessWidget {
  const SettingsView({
    super.key,
    required this.viewModel,
  });

  final CalendarViewModel viewModel;

  Future<void> _confirmClearNotes(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف جميع الملاحظات؟'),
        content: const Text(
          'سيتم حذف جميع الملاحظات والتذكيرات المحفوظة على جهازك ولا يمكن التراجع عن ذلك.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            child: const Text('حذف الكل'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await viewModel.clearAllUserEvents();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف جميع الملاحظات المحلية.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final settings = viewModel.settings;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الإعدادات',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              // Moon sighting adjustment
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.nightlight_round, color: colors.primary),
                          const SizedBox(width: 10),
                          Text(
                            'تعديل رؤية الهلال',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'اضبط فرق الأيام (-2 إلى +2) لمطابقة رؤية الهلال الرسمية في بلدك مقارنةً بتقويم أم القرى.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Center(
                        child: SegmentedButton<int>(
                          showSelectedIcon: false,
                          segments: [-2, -1, 0, 1, 2].map((offset) {
                            final prefix = offset > 0 ? '+' : '';
                            return ButtonSegment(
                              value: offset,
                              label: Text('$prefix${viewModel.fmt(offset)}'),
                            );
                          }).toList(),
                          selected: {settings.dayOffset},
                          onSelectionChanged: (selection) {
                            viewModel.updateDayOffset(selection.first);
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: Text(
                          'تاريخ اليوم الحالي: ${viewModel.fmt(viewModel.today.day)} ${viewModel.today.monthName} ${viewModel.fmt(viewModel.today.year)} هـ',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Display preferences
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'العرض والتنسيق',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(Icons.pin_rounded),
                        title: const Text('الأرقام العربية الشرقية (١٢٣)'),
                        subtitle: const Text(
                          'إيقاف الخيار يعرض الأرقام العالمية (123)',
                        ),
                        value: settings.useArabicNumerals,
                        onChanged: viewModel.updateUseArabicNumerals,
                      ),
                      const Divider(height: 20),
                      Text(
                        'بداية الأسبوع',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(
                              value: DateTime.saturday,
                              label: Text('السبت'),
                            ),
                            ButtonSegment(
                              value: DateTime.sunday,
                              label: Text('الأحد'),
                            ),
                            ButtonSegment(
                              value: DateTime.monday,
                              label: Text('الاثنين'),
                            ),
                          ],
                          selected: {settings.weekStartDay},
                          onSelectionChanged: (selection) {
                            viewModel.updateWeekStartDay(selection.first);
                          },
                        ),
                      ),
                      const Divider(height: 24),
                      Text(
                        'المظهر',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(Icons.brightness_auto_rounded),
                              label: Text('تلقائي'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode_rounded),
                              label: Text('فاتح'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode_rounded),
                              label: Text('داكن'),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (selection) {
                            viewModel.updateThemeMode(selection.first);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Local data management
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  leading: Icon(
                    Icons.delete_sweep_rounded,
                    color: viewModel.userEvents.isEmpty
                        ? colors.onSurfaceVariant
                        : colors.error,
                  ),
                  title: const Text('حذف جميع الملاحظات المحلية'),
                  subtitle: Text(
                    'عدد الملاحظات المحفوظة: ${viewModel.fmt(viewModel.userEvents.length)}',
                  ),
                  enabled: viewModel.userEvents.isNotEmpty,
                  onTap: () => _confirmClearNotes(context),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/icon/app_icon.png',
                        width: 48,
                        height: 48,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'التقويم الهجري • تقويم أم القرى (${viewModel.fmt(1356)}–${viewModel.fmt(1500)} هـ)',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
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
    );
  }
}
