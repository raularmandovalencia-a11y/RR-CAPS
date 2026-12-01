import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class Calle {
  static const Color asfalto = Color(0xFF0D0D0D);
  static const Color concreto = Color(0xFF1A1A1A);
  static const Color grafito = Color(0xFF2A2A2A);
  static const Color tiza = Color(0xFFF2F2F2);
  static const Color humo = Color(0xFF9A9A9A);
  static const Color neon = Color(0xFFD4FF00);
  static const Color fuego = Color(0xFFFF3B1F);
  static const Color sticker = Color(0xFFFF2E93);

  static TextStyle titular({double size = 28, Color color = tiza}) =>
      GoogleFonts.anton(
        fontSize: size,
        color: color,
        letterSpacing: 1.2,
        height: 1.05,
      );

  static TextStyle tag({double size = 12, Color color = asfalto}) =>
      GoogleFonts.spaceGrotesk(
        fontSize: size,
        color: color,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
      );

  static List<BoxShadow> sombraDura([Color color = neon, double d = 4]) => [
        BoxShadow(color: color, offset: Offset(d, d), blurRadius: 0),
      ];

  static ThemeData tema() {
    const ColorScheme colores = ColorScheme.dark(
      primary: neon,
      onPrimary: asfalto,
      secondary: sticker,
      onSecondary: Colors.white,
      tertiary: sticker,
      onTertiary: Colors.white,
      error: fuego,
      onError: Colors.white,
      errorContainer: fuego,
      onErrorContainer: Colors.white,
      primaryContainer: neon,
      onPrimaryContainer: asfalto,
      surface: asfalto,
      onSurface: tiza,
      onSurfaceVariant: humo,
      surfaceContainerHighest: concreto,
      outline: tiza,
      outlineVariant: grafito,
    );

    final TextTheme textos =
        GoogleFonts.spaceGroteskTextTheme(ThemeData.dark().textTheme).apply(
      bodyColor: tiza,
      displayColor: tiza,
    );

    const RoundedRectangleBorder esquinasDuras = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(4)),
    );

    final TextStyle textoBoton = GoogleFonts.spaceGrotesk(
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colores,
      scaffoldBackgroundColor: asfalto,
      textTheme: textos,
      appBarTheme: AppBarTheme(
        backgroundColor: asfalto,
        foregroundColor: tiza,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: titular(size: 26),
        shape: const Border(bottom: BorderSide(color: grafito, width: 2)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: neon,
          foregroundColor: asfalto,
          disabledBackgroundColor: grafito,
          shape: esquinasDuras,
          textStyle: textoBoton,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tiza,
          side: const BorderSide(color: tiza, width: 2),
          shape: esquinasDuras,
          textStyle: textoBoton,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tiza,
          textStyle: textoBoton,
          shape: esquinasDuras,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: neon,
        foregroundColor: asfalto,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          side: BorderSide(color: asfalto, width: 2),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: concreto,
        labelStyle: const TextStyle(color: humo),
        floatingLabelStyle: const TextStyle(color: neon),
        hintStyle: const TextStyle(color: humo),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(color: grafito, width: 2),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(color: grafito, width: 2),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(color: neon, width: 2),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) =>
              s.contains(WidgetState.selected) ? asfalto : humo,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) =>
              s.contains(WidgetState.selected) ? neon : grafito,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: concreto,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          side: BorderSide(color: neon, width: 2),
        ),
        titleTextStyle: titular(size: 24),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: neon,
        contentTextStyle: tag(size: 14),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: concreto,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          side: BorderSide(color: grafito, width: 2),
        ),
        textStyle: textoBoton.copyWith(color: tiza),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: neon),
      tooltipTheme: TooltipThemeData(
        decoration: const BoxDecoration(color: neon),
        textStyle: tag(),
      ),
    );
  }
}
