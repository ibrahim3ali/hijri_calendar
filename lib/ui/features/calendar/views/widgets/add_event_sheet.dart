import 'package:flutter/material.dart';
import 'package:hijri_calendar/domain/models/hijri_date_info.dart';
import 'package:hijri_calendar/ui/features/calendar/view_models/calendar_view_model.dart';

/// Shows a modal bottom sheet for adding a local offline note on [date].
Future<void> showAddEventSheet({
  required BuildContext context,
  required CalendarViewModel viewModel,
  required HijriDateInfo date,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _AddEventSheetContent(
      viewModel: viewModel,
      date: date,
    ),
  );
}

class _AddEventSheetContent extends StatefulWidget {
  const _AddEventSheetContent({
    required this.viewModel,
    required this.date,
  });

  final CalendarViewModel viewModel;
  final HijriDateInfo date;

  @override
  State<_AddEventSheetContent> createState() => _AddEventSheetContentState();
}

class _AddEventSheetContentState extends State<_AddEventSheetContent> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    await widget.viewModel.addUserEvent(
      hijriYear: widget.date.year,
      hijriMonth: widget.date.month,
      hijriDay: widget.date.day,
      title: _titleController.text,
      notes: _notesController.text,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final viewModel = widget.viewModel;
    final date = widget.date;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 6,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'إضافة ملاحظة محلية',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${date.weekdayName}، ${viewModel.fmt(date.day)} ${date.monthName} ${viewModel.fmt(date.year)} هـ • ${viewModel.fmtGregorian(date.gregorianDate)} م',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              autofocus: true,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'عنوان الملاحظة أو التذكير',
                hintText: 'مثال: صيام تطوع، مناسبة عائلية...',
                prefixIcon: Icon(Icons.edit_calendar_rounded),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'يرجى كتابة عنوان الملاحظة';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'تفاصيل إضافية (اختياري)',
                alignLabelWithHint: true,
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 42),
                  child: Icon(Icons.notes_rounded),
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _saving ? null : _submit,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.save_rounded),
              label: const Text('حفظ الملاحظة'),
            ),
          ],
        ),
      ),
    );
  }
}
