import 'package:material_ui/material_ui.dart';

/// Paleta editorial calma (baixo ruído visual) para uso confortável com TDAH.
class RitmoPalette extends ThemeExtension<RitmoPalette> {
  const RitmoPalette({
    required this.paper,
    required this.surface,
    required this.hairline,
    required this.mutedText,
    required this.accentSoft,
    required this.warning,
  });

  final Color paper;
  final Color surface;
  final Color hairline;
  final Color mutedText;
  final Color accentSoft;
  final Color warning;

  static const light = RitmoPalette(
    paper: Color(0xFFFAF9F6),
    surface: Color(0xFFFFFFFF),
    hairline: Color(0xFFE2DFD8),
    mutedText: Color(0xFF565551),
    accentSoft: Color(0x2124594C),
    warning: Color(0xFF9A5B13),
  );

  static const dark = RitmoPalette(
    paper: Color(0xFF121314),
    surface: Color(0xFF1A1C1E),
    hairline: Color(0xFF2D3134),
    mutedText: Color(0xFFB4B3AD),
    accentSoft: Color(0x2E6FC2AC),
    warning: Color(0xFFE0A458),
  );

  @override
  RitmoPalette copyWith({
    Color? paper,
    Color? surface,
    Color? hairline,
    Color? mutedText,
    Color? accentSoft,
    Color? warning,
  }) {
    return RitmoPalette(
      paper: paper ?? this.paper,
      surface: surface ?? this.surface,
      hairline: hairline ?? this.hairline,
      mutedText: mutedText ?? this.mutedText,
      accentSoft: accentSoft ?? this.accentSoft,
      warning: warning ?? this.warning,
    );
  }

  @override
  RitmoPalette lerp(ThemeExtension<RitmoPalette>? other, double t) {
    if (other is! RitmoPalette) return this;
    return RitmoPalette(
      paper: Color.lerp(paper, other.paper, t) ?? paper,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      hairline: Color.lerp(hairline, other.hairline, t) ?? hairline,
      mutedText: Color.lerp(mutedText, other.mutedText, t) ?? mutedText,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
    );
  }
}

abstract final class RitmoTheme {
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static ThemeData light() {
    const primary = Color(0xFF24594C);
    const ink = Color(0xFF18181B);
    const scheme = ColorScheme.light(
      primary: primary,
      onPrimary: Color(0xFFFFFFFF),
      surface: Color(0xFFFAF9F6),
      onSurface: ink,
      surfaceContainerHighest: Color(0xFFF0EEE9),
      // `outline` >= 3:1 para bordas de campos e controles; `outlineVariant` decorativo.
      outline: Color(0xFF7B7973),
      outlineVariant: Color(0xFFE2DFD8),
      error: Color(0xFFB3261E),
      onError: Color(0xFFFFFFFF),
    );
    return _build(scheme, RitmoPalette.light);
  }

  static ThemeData dark() {
    const primary = Color(0xFF6FC2AC);
    const ink = Color(0xFFF2F2EE);
    const scheme = ColorScheme.dark(
      primary: primary,
      onPrimary: Color(0xFF0E241E),
      surface: Color(0xFF121314),
      onSurface: ink,
      surfaceContainerHighest: Color(0xFF222528),
      outline: Color(0xFF767A7E),
      outlineVariant: Color(0xFF2D3134),
      error: Color(0xFFF28B82),
      onError: Color(0xFF3E0A07),
    );
    return _build(scheme, RitmoPalette.dark);
  }

  static ThemeData _build(ColorScheme scheme, RitmoPalette palette) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.paper,
      extensions: [palette],
      dividerTheme: DividerThemeData(
        color: palette.hairline,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.paper,
        indicatorColor: palette.accentSoft,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? scheme.primary : palette.mutedText,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected ? scheme.primary : palette.mutedText,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: palette.paper,
        indicatorColor: palette.accentSoft,
        selectedIconTheme: IconThemeData(color: scheme.primary),
        unselectedIconTheme: IconThemeData(color: palette.mutedText),
        selectedLabelTextStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: scheme.primary,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: palette.mutedText,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        modalBackgroundColor: palette.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.surface,
        contentTextStyle: TextStyle(color: scheme.onSurface, fontSize: 13),
        actionTextColor: scheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.paper,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
    );
  }
}

extension RitmoThemeContext on BuildContext {
  RitmoPalette get ritmoPalette =>
      Theme.of(this).extension<RitmoPalette>() ?? RitmoPalette.light;
}
