import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hijri_calendar/ui/core/theme/app_theme.dart';
import 'package:hijri_calendar/ui/core/widgets/islamic_pattern_bg.dart';
import 'package:hijri_calendar/ui/features/calendar/view_models/calendar_view_model.dart';
import 'package:hijri_calendar/ui/features/home/views/home_shell_view.dart';

/// Branded animated splash screen that matches the native launch background,
/// ensures persisted preferences are loaded, and fades into [HomeShellView].
class SplashView extends StatefulWidget {
  const SplashView({
    super.key,
    required this.viewModel,
    this.minDisplayDuration = const Duration(milliseconds: 1200),
  });

  final CalendarViewModel viewModel;
  final Duration minDisplayDuration;

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );
    _controller.forward();
    _prepareAndNavigate();
  }

  Future<void> _prepareAndNavigate() async {
    await Future.wait<void>([
      widget.viewModel.initialize(),
      Future<void>.delayed(widget.minDisplayDuration),
    ]);
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (context, animation, secondaryAnimation) =>
            HomeShellView(viewModel: widget.viewModel),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final palette = context.palette;
    final overlayStyle = AppTheme.systemOverlayStyle(brightness).copyWith(
      systemNavigationBarColor: palette.heroEnd,
      systemNavigationBarIconBrightness: Brightness.light,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: palette.heroEnd,
        body: IslamicPatternBackground(
          borderRadius: BorderRadius.zero,
          child: SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.28),
                              blurRadius: 28,
                              offset: const Offset(0, 12),
                            ),
                          ],
                          border: Border.all(
                            color: palette.heroGold.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(28.5),
                          child: Image.asset(
                            'assets/icon/app_icon.png',
                            width: 124,
                            height: 124,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'التقويم الهجري',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              color: palette.heroGold,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'تقويم أم القرى',
                        style:
                            Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: palette.heroOnSurfaceMuted,
                                  fontWeight: FontWeight.w500,
                                ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
