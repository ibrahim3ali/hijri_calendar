import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hijri_calendar/data/repositories/calendar_repository.dart';
import 'package:hijri_calendar/data/services/hijri_calendar_service.dart';
import 'package:hijri_calendar/data/services/local_storage_service.dart';
import 'package:hijri_calendar/main.dart';
import 'package:hijri_calendar/ui/core/theme/app_theme.dart';
import 'package:hijri_calendar/ui/features/calendar/view_models/calendar_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Splash screen displays branding and transitions to calendar',
      (tester) async {
    final repo = CalendarRepository(
      calendarService: const HijriCalendarService(),
      storageService: LocalStorageService(),
    );
    final viewModel = CalendarViewModel(repository: repo);

    await tester.pumpWidget(HijriCalendarApp(viewModel: viewModel));
    await tester.pump();

    expect(find.text('التقويم الهجري'), findsOneWidget);
    expect(find.text('تقويم أم القرى'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('التقويم'), findsOneWidget);
    expect(find.text('المناسبات'), findsOneWidget);
  });

  testWidgets('App renders offline Arabic calendar and navigates between tabs',
      (tester) async {
    final repo = CalendarRepository(
      calendarService: const HijriCalendarService(),
      storageService: LocalStorageService(),
    );
    final viewModel = CalendarViewModel(repository: repo);
    await viewModel.initialize();

    await tester.pumpWidget(
      HijriCalendarApp(viewModel: viewModel, showSplash: false),
    );
    await tester.pumpAndSettle();

    // Verify offline badge text is not shown to the user
    expect(find.text('يعمل بدون إنترنت'), findsNothing);
    expect(find.text('التقويم'), findsOneWidget);
    expect(find.text('المناسبات'), findsOneWidget);
    expect(find.text('التحويل'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);

    // Navigate to Events tab
    await tester.tap(find.text('المناسبات'));
    await tester.pumpAndSettle();
    expect(find.text('المناسبات والملاحظات'), findsOneWidget);
    expect(find.text('المناسبات الإسلامية'), findsOneWidget);

    // Navigate to Converter tab
    await tester.tap(find.text('التحويل'));
    await tester.pumpAndSettle();
    expect(find.text('محول التاريخ'), findsOneWidget);
    expect(find.text('ميلادي إلى هجري'), findsOneWidget);

    // Navigate to Settings tab and toggle numerals
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    expect(find.text('تعديل رؤية الهلال'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsOneWidget);

    // Verify status bar overlay style is explicitly configured with emerald color
    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
    );
    expect(region.value.statusBarColor, AppTheme.emeraldDeep);
    expect(region.value.statusBarIconBrightness, Brightness.light);
  });

  testWidgets('Paints colored status bar background when top inset is present',
      (tester) async {
    tester.view.padding = const FakeViewPadding(
      top: 96, // 32 logical px at default 3.0 dpr
    );
    addTearDown(tester.view.resetPadding);

    final repo = CalendarRepository(
      calendarService: const HijriCalendarService(),
      storageService: LocalStorageService(),
    );
    final viewModel = CalendarViewModel(repository: repo);
    await viewModel.initialize();

    await tester.pumpWidget(
      HijriCalendarApp(viewModel: viewModel, showSplash: false),
    );
    await tester.pumpAndSettle();

    final statusBar = find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.color == AppTheme.emeraldDeep &&
          widget.constraints?.maxHeight == 32,
    );
    expect(statusBar, findsOneWidget);
  });
}
