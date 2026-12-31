import 'package:material_ui/material_ui.dart';

/// Material 3 design system for TREVIA using Forest Green and Leaf Green.
abstract final class AppTheme {
  // Core brand palette.
  static const Color forestGreen = Color(0xFF1B4D3E);
  static const Color leafGreen = Color(0xFF4CAF50);
  static const Color deepLeafGreen = Color(0xFF2E7D32);
  static const Color softLeafGreen = Color(0xFF81C784);
  static const Color lightMoss = Color(0xFFD9EDE0);
  static const Color darkMoss = Color(0xFF1D332A);

  // Surface backgrounds.
  static const Color lightCanvas = Color(0xFFF3F7F4);
  static const Color darkCanvas = Color(0xFF0E1512);

  // Backward-compatible alias referenced by older code.
  static const Color seed = forestGreen;

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: forestGreen,
      brightness: Brightness.light,
    ).copyWith(
      primary: forestGreen,
      onPrimary: Colors.white,
      primaryContainer: lightMoss,
      onPrimaryContainer: const Color(0xFF0B2E22),
      secondary: deepLeafGreen,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFDDF3DF),
      onSecondaryContainer: const Color(0xFF0F3813),
      tertiary: leafGreen,
      onTertiary: Colors.white,
      surface: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFEEF4F0),
      surfaceContainer: const Color(0xFFE6EFE9),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: lightCanvas,
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: forestGreen,
      brightness: Brightness.dark,
    ).copyWith(
      primary: softLeafGreen,
      onPrimary: const Color(0xFF0B281D),
      primaryContainer: darkMoss,
      onPrimaryContainer: const Color(0xFFCDEBD7),
      secondary: leafGreen,
      onSecondary: const Color(0xFF08290C),
      secondaryContainer: const Color(0xFF1C3B22),
      onSecondaryContainer: const Color(0xFFC8EBC9),
      tertiary: const Color(0xFFA5D6A7),
      onTertiary: const Color(0xFF0F2F12),
      surface: const Color(0xFF151E1A),
      surfaceContainerLow: const Color(0xFF18231E),
      surfaceContainer: const Color(0xFF1F2D27),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: darkCanvas,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
  }) {
    final radius14 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        margin: EdgeInsets.zero,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primaryContainer,
        elevation: 0,
        height: 70,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: colorScheme.onPrimaryContainer);
          }
          return IconThemeData(color: colorScheme.onSurfaceVariant);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: radius14,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: radius14,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: colorScheme.outlineVariant),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
