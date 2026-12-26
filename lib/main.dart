import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hijri_calendar/data/repositories/calendar_repository.dart';
import 'package:hijri_calendar/data/services/hijri_calendar_service.dart';
import 'package:hijri_calendar/data/services/local_storage_service.dart';
import 'package:hijri_calendar/ui/core/theme/app_theme.dart';
import 'package:hijri_calendar/ui/features/calendar/view_models/calendar_view_model.dart';
import 'package:hijri_calendar/ui/features/home/views/home_shell_view.dart';
import 'package:hijri_calendar/ui/features/splash/views/splash_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = CalendarRepository(
    calendarService: const HijriCalendarService(),
    storageService: LocalStorageService(),
  );
  final viewModel = CalendarViewModel(repository: repository);

  runApp(HijriCalendarApp(viewModel: viewModel));
}

/// Root widget configured for Arabic (RTL) Material 3 experience with a
/// branded splash screen that initializes persisted preferences.
class HijriCalendarApp extends StatelessWidget {
  const HijriCalendarApp({
    super.key,
    required this.viewModel,
    this.showSplash = true,
  });

  final CalendarViewModel viewModel;
  final bool showSplash;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return MaterialApp(
          title: 'التقويم الهجري',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [
            Locale('ar'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: viewModel.settings.themeMode,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          home: showSplash
              ? SplashView(viewModel: viewModel)
              : HomeShellView(viewModel: viewModel),
        );
      },
    );
  }
}
