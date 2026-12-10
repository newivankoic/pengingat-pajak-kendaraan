import 'package:material_ui/material_ui.dart';

/// Token warna dari design-spec v2.
class AppColors {
  static const bg = Color(0xFFEEF0EE);
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFD5DAD7);
  static const line2 = Color(0xFFE7EAE8);
  static const ink = Color(0xFF14191C);
  static const ink2 = Color(0xFF434B50);
  static const ink3 = Color(0xFF5E676C);
  static const act = Color(0xFF0D5C63);
  static const ok = Color(0xFF2E6A45);
  static const okBg = Color(0xFFE2EFE6);
  static const due = Color(0xFF8A5A00);
  static const dueBg = Color(0xFFFBEFD5);
  static const dueBar = Color(0xFFD99A1E);
  static const late = Color(0xFFA3261C);
  static const lateBg = Color(0xFFF8E1DE);
}

const kCondensed = 'BarlowCondensed';
const kTabular = [FontFeature.tabularFigures()];

ThemeData buildTheme() {
  const radius6 = BorderRadius.all(Radius.circular(6));
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.act,
    primary: AppColors.act,
    onPrimary: Colors.white,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    error: AppColors.late,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'Barlow');
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: kCondensed,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
    ),
    cardTheme: const CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: AppColors.line),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: radius6,
        borderSide: BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius6,
        borderSide: BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius6,
        borderSide: BorderSide(color: AppColors.act, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius6,
        borderSide: BorderSide(color: AppColors.late),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.act,
        minimumSize: const Size.fromHeight(48),
        shape: const RoundedRectangleBorder(borderRadius: radius6),
        textStyle: const TextStyle(fontFamily: 'Barlow', fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        minimumSize: const Size(48, 48),
        side: const BorderSide(color: AppColors.line),
        shape: const RoundedRectangleBorder(borderRadius: radius6),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.act,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.act.withValues(alpha: 0.12),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 12,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? AppColors.act : AppColors.ink3,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: AppColors.surface,
        selectedForegroundColor: AppColors.ink,
        backgroundColor: AppColors.line2,
        foregroundColor: AppColors.ink2,
        side: const BorderSide(color: AppColors.line),
        shape: const RoundedRectangleBorder(borderRadius: radius6),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line2, space: 1),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
