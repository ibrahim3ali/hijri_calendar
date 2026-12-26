import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hijri_calendar/ui/core/theme/app_theme.dart';
import 'package:hijri_calendar/ui/features/calendar/view_models/calendar_view_model.dart';
import 'package:hijri_calendar/ui/features/calendar/views/calendar_view.dart';
import 'package:hijri_calendar/ui/features/converter/views/converter_view.dart';
import 'package:hijri_calendar/ui/features/events/views/events_view.dart';
import 'package:hijri_calendar/ui/features/settings/views/settings_view.dart';

/// Root navigation shell connecting the four offline Hijri calendar tabs.
class HomeShellView extends StatefulWidget {
  const HomeShellView({
    super.key,
    required this.viewModel,
  });

  final CalendarViewModel viewModel;

  @override
  State<HomeShellView> createState() => _HomeShellViewState();
}

class _HomeShellViewState extends State<HomeShellView>
    with WidgetsBindingObserver {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.viewModel.refreshToday();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final brightness = Theme.of(context).brightness;
        final topInset = MediaQuery.paddingOf(context).top;
        final overlayStyle = AppTheme.systemOverlayStyle(brightness);
        final statusColor = AppTheme.statusBarColor(brightness);

        final pages = [
          CalendarView(viewModel: widget.viewModel),
          EventsView(
            viewModel: widget.viewModel,
            onJumpToDate: () => setState(() => _currentIndex = 0),
          ),
          ConverterView(
            viewModel: widget.viewModel,
            onOpenInCalendar: () => setState(() => _currentIndex = 0),
          ),
          SettingsView(viewModel: widget.viewModel),
        ];

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayStyle,
          child: Scaffold(
            body: Column(
              children: [
                if (topInset > 0)
                  Container(
                    height: topInset,
                    width: double.infinity,
                    color: statusColor,
                  ),
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: IndexedStack(
                      index: _currentIndex,
                      children: pages,
                    ),
                  ),
                ),
              ],
            ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() => _currentIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month_rounded),
                label: 'التقويم',
              ),
              NavigationDestination(
                icon: Icon(Icons.auto_awesome_outlined),
                selectedIcon: Icon(Icons.auto_awesome_rounded),
                label: 'المناسبات',
              ),
              NavigationDestination(
                icon: Icon(Icons.swap_horiz_rounded),
                selectedIcon: Icon(Icons.swap_horizontal_circle_rounded),
                label: 'التحويل',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings_rounded),
                label: 'الإعدادات',
              ),
            ],
          ),
          ),
        );
      },
    );
  }
}
