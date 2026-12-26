import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Semantic color tokens ensuring a cohesive Emerald, Antique Gold & Pearl Jade
/// palette across every screen, widget, and theme brightness.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.statusBar,
    required this.heroStart,
    required this.heroEnd,
    required this.heroOnSurface,
    required this.heroOnSurfaceMuted,
    required this.heroGold,
    required this.heroButtonForeground,
    required this.heroButtonBackground,
    required this.gold,
    required this.goldContainer,
    required this.onGoldContainer,
    required this.whiteDay,
    required this.whiteDayContainer,
    required this.onWhiteDayContainer,
    required this.noteDot,
    required this.cardBorder,
    required this.navBackground,
    required this.navIndicator,
    required this.navSelected,
    required this.navUnselected,
  });

  final Color statusBar;
  final Color heroStart;
  final Color heroEnd;
  final Color heroOnSurface;
  final Color heroOnSurfaceMuted;
  final Color heroGold;
  final Color heroButtonForeground;
  final Color heroButtonBackground;
  final Color gold;
  final Color goldContainer;
  final Color onGoldContainer;
  final Color whiteDay;
  final Color whiteDayContainer;
  final Color onWhiteDayContainer;
  final Color noteDot;
  final Color cardBorder;
  final Color navBackground;
  final Color navIndicator;
  final Color navSelected;
  final Color navUnselected;

  static const AppPalette light = AppPalette(
    statusBar: Color(0xFF094738),
    heroStart: Color(0xFF0F6B54),
    heroEnd: Color(0xFF084234),
    heroOnSurface: Colors.white,
    heroOnSurfaceMuted: Color(0xDDEEF6F3),
    heroGold: Color(0xFFF3D587),
    heroButtonForeground: Color(0xFF094738),
    heroButtonBackground: Colors.white,
    gold: Color(0xFFB98B2E),
    goldContainer: Color(0xFFFAF2DF),
    onGoldContainer: Color(0xFF694B0F),
    whiteDay: Color(0xFF237B70),
    whiteDayContainer: Color(0xFFE2F2F0),
    onWhiteDayContainer: Color(0xFF144B44),
    noteDot: Color(0xFF0F6B54),
    cardBorder: Color(0xFFE0EAE5),
    navBackground: Colors.white,
    navIndicator: Color(0xFFE1EFEA),
    navSelected: Color(0xFF0F6B54),
    navUnselected: Color(0xFF5E716A),
  );

  static const AppPalette dark = AppPalette(
    statusBar: Color(0xFF0A241E),
    heroStart: Color(0xFF115241),
    heroEnd: Color(0xFF0A2E25),
    heroOnSurface: Color(0xFFF2F7F5),
    heroOnSurfaceMuted: Color(0xCCCEE0DA),
    heroGold: Color(0xFFEBCA75),
    heroButtonForeground: Color(0xFF0A2E25),
    heroButtonBackground: Color(0xFFEBCA75),
    gold: Color(0xFFE0B85A),
    goldContainer: Color(0xFF352A14),
    onGoldContainer: Color(0xFFF5DE9B),
    whiteDay: Color(0xFF6CD1C4),
    whiteDayContainer: Color(0xFF163632),
    onWhiteDayContainer: Color(0xFFC8F3EC),
    noteDot: Color(0xFF4CC3A1),
    cardBorder: Color(0xFF223630),
    navBackground: Color(0xFF13201C),
    navIndicator: Color(0xFF1B4539),
    navSelected: Color(0xFF4CC3A1),
    navUnselected: Color(0xFF94AAA2),
  );

  @override
  AppPalette copyWith({
    Color? statusBar,
    Color? heroStart,
    Color? heroEnd,
    Color? heroOnSurface,
    Color? heroOnSurfaceMuted,
    Color? heroGold,
    Color? heroButtonForeground,
    Color? heroButtonBackground,
    Color? gold,
    Color? goldContainer,
    Color? onGoldContainer,
    Color? whiteDay,
    Color? whiteDayContainer,
    Color? onWhiteDayContainer,
    Color? noteDot,
    Color? cardBorder,
    Color? navBackground,
    Color? navIndicator,
    Color? navSelected,
    Color? navUnselected,
  }) {
    return AppPalette(
      statusBar: statusBar ?? this.statusBar,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      heroOnSurface: heroOnSurface ?? this.heroOnSurface,
      heroOnSurfaceMuted: heroOnSurfaceMuted ?? this.heroOnSurfaceMuted,
      heroGold: heroGold ?? this.heroGold,
      heroButtonForeground: heroButtonForeground ?? this.heroButtonForeground,
      heroButtonBackground: heroButtonBackground ?? this.heroButtonBackground,
      gold: gold ?? this.gold,
      goldContainer: goldContainer ?? this.goldContainer,
      onGoldContainer: onGoldContainer ?? this.onGoldContainer,
      whiteDay: whiteDay ?? this.whiteDay,
      whiteDayContainer: whiteDayContainer ?? this.whiteDayContainer,
      onWhiteDayContainer: onWhiteDayContainer ?? this.onWhiteDayContainer,
      noteDot: noteDot ?? this.noteDot,
      cardBorder: cardBorder ?? this.cardBorder,
      navBackground: navBackground ?? this.navBackground,
      navIndicator: navIndicator ?? this.navIndicator,
      navSelected: navSelected ?? this.navSelected,
      navUnselected: navUnselected ?? this.navUnselected,
    );
  }

  @override
  AppPalette lerp(covariant ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      statusBar: Color.lerp(statusBar, other.statusBar, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
      heroOnSurface: Color.lerp(heroOnSurface, other.heroOnSurface, t)!,
      heroOnSurfaceMuted:
          Color.lerp(heroOnSurfaceMuted, other.heroOnSurfaceMuted, t)!,
      heroGold: Color.lerp(heroGold, other.heroGold, t)!,
      heroButtonForeground:
          Color.lerp(heroButtonForeground, other.heroButtonForeground, t)!,
      heroButtonBackground:
          Color.lerp(heroButtonBackground, other.heroButtonBackground, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldContainer: Color.lerp(goldContainer, other.goldContainer, t)!,
      onGoldContainer: Color.lerp(onGoldContainer, other.onGoldContainer, t)!,
      whiteDay: Color.lerp(whiteDay, other.whiteDay, t)!,
      whiteDayContainer:
          Color.lerp(whiteDayContainer, other.whiteDayContainer, t)!,
      onWhiteDayContainer:
          Color.lerp(onWhiteDayContainer, other.onWhiteDayContainer, t)!,
      noteDot: Color.lerp(noteDot, other.noteDot, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      navBackground: Color.lerp(navBackground, other.navBackground, t)!,
      navIndicator: Color.lerp(navIndicator, other.navIndicator, t)!,
      navSelected: Color.lerp(navSelected, other.navSelected, t)!,
      navUnselected: Color.lerp(navUnselected, other.navUnselected, t)!,
    );
  }
}

/// Convenience accessor for [AppPalette] tokens from any [BuildContext].
extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppPalette.dark
          : AppPalette.light);
}

/// Unified Emerald & Antique Gold Material 3 theme with zero network fonts.
class AppTheme {
  static const Color emeraldPrimary = Color(0xFF0F6B54);
  static const Color emeraldDeep = Color(0xFF094738);
  static const Color darkStatusBar = Color(0xFF0A241E);
  static const Color emeraldSoft = Color(0xFFE1EFEA);
  static const Color goldAccent = Color(0xFFB98B2E);
  static const Color goldSoft = Color(0xFFFAF2DF);
  static const Color surfaceCream = Color(0xFFF6F8F6);
  static const Color darkBg = Color(0xFF0C1412);
  static const Color darkSurface = Color(0xFF13201C);
  static const Color darkSurfaceHigh = Color(0xFF1B2C27);

  /// Background color painted behind the system status/notification bar.
  static Color statusBarColor(Brightness brightness) {
    return brightness == Brightness.dark
        ? AppPalette.dark.statusBar
        : AppPalette.light.statusBar;
  }

  /// System UI overlay style keeping status bar icons crisp across Android & iOS.
  static SystemUiOverlayStyle systemOverlayStyle(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    return SystemUiOverlayStyle(
      statusBarColor: palette.statusBar,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: palette.navBackground,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
    );
  }

  static ThemeData light() {
    const p = AppPalette.light;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: emeraldPrimary,
      brightness: Brightness.light,
      primary: emeraldPrimary,
      onPrimary: Colors.white,
      primaryContainer: emeraldSoft,
      onPrimaryContainer: emeraldDeep,
      secondary: p.gold,
      onSecondary: Colors.white,
      secondaryContainer: p.goldContainer,
      onSecondaryContainer: p.onGoldContainer,
      surface: surfaceCream,
      onSurface: const Color(0xFF192822),
      onSurfaceVariant: const Color(0xFF566A62),
      outlineVariant: p.cardBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      extensions: const [p],
      scaffoldBackgroundColor: surfaceCream,
      dividerColor: p.cardBorder,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: emeraldDeep,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: systemOverlayStyle(Brightness.light),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.cardBorder),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: emeraldSoft,
        side: BorderSide(color: p.cardBorder),
        labelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: Color(0xFF192822),
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: emeraldDeep,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.navBackground,
        indicatorColor: p.navIndicator,
        elevation: 0,
        height: 70,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? p.navSelected : p.navUnselected,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? p.navSelected : p.navUnselected,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceCream,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: emeraldPrimary, width: 1.5),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: p.cardBorder),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return emeraldSoft;
            return Colors.white;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return emeraldDeep;
            return const Color(0xFF42564E);
          }),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }

  static ThemeData dark() {
    const p = AppPalette.dark;
    const primary = Color(0xFF4CC3A1);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: emeraldPrimary,
      brightness: Brightness.dark,
      primary: primary,
      onPrimary: const Color(0xFF06291F),
      primaryContainer: const Color(0xFF143C31),
      onPrimaryContainer: const Color(0xFFB5EFE0),
      secondary: p.gold,
      onSecondary: const Color(0xFF332300),
      secondaryContainer: p.goldContainer,
      onSecondaryContainer: p.onGoldContainer,
      surface: darkSurface,
      onSurface: const Color(0xFFE7F0EC),
      onSurfaceVariant: const Color(0xFF94AAA2),
      outlineVariant: p.cardBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      extensions: const [p],
      scaffoldBackgroundColor: darkBg,
      dividerColor: p.cardBorder,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFFE7F0EC),
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: systemOverlayStyle(Brightness.dark),
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.cardBorder),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkSurface,
        selectedColor: const Color(0xFF143C31),
        side: BorderSide(color: p.cardBorder),
        labelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: Color(0xFFE7F0EC),
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFFB5EFE0),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.navBackground,
        indicatorColor: p.navIndicator,
        elevation: 0,
        height: 70,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? p.navSelected : p.navUnselected,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? p.navSelected : p.navUnselected,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurfaceHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primary, width: 1.5),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: p.cardBorder),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const Color(0xFF143C31);
            }
            return darkSurface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const Color(0xFFB5EFE0);
            }
            return const Color(0xFFAABDB6);
          }),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: darkSurface,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
