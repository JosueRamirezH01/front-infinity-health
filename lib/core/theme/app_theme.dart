import 'package:flutter/material.dart';


class AppColors {

  static const primary        = Color(0xFF0F6DAB);
  static const primary90      = Color(0xFF098AD3);
  static const primary70      = Color(0xFF2297D8);
  static const primary50      = Color(0xFF84C5E9);
  static const primary30      = Color(0xFFC1E2F4);

  /// Negro secundario — textos principales, íconos sobre fondo claro
  static const secondary      = Color(0xFF1C2323);
  static const secondary80    = Color(0xFF3B4646);
  static const secondary60    = Color(0xFF5A6868);
  static const secondary40    = Color(0xFF8A9898);
  static const secondary20    = Color(0xFFBDC8C8);
  static const secondary10    = Color(0xFFDEE4E4);

  /// Blanco puro — superficie de cards, modales, inputs
  static const white          = Color(0xFFFFFFFF);

  static const success = Color(0xFF0E7A37);
  static const success90 = Color(0xFFB4E4C1);
  static const success70 = Color(0xFF76D199);
  static const success50 = Color(0xFFC7EBD0);
  static const success30 = Color(0xFFECF8EF);


  static const warningOrange = Color(0xFF833A0D);
  static const warningOrange90 = Color(0xFFF59E0B);
  static const warningOrange70 = Color(0xFFF6A823);
  static const warningOrange50 = Color(0xFFF7B648);
  static const warningOrange30 = Color(0xFFF6E7C2);

  static const warningRed = Color(0xFFC62222);
  static const warningRed90 = Color(0xFFDC2626);
  static const warningRed70 = Color(0xFFDF3C3C);
  static const warningRed50 = Color(0xFFE55C5C);
  static const warningRed30 = Color(0xFFFAE4E4);

  /// Fondo alterno — pantallas, secciones separadoras
  static const backgroundAlt  = Color(0xFFF5F8FA);

  static const dataBlue       = Color(0xFF61A8E5);
  static const dataBlue10     = Color(0xFFEAF3FC);

  /// Lavanda / Suave Relax — bienestar mental, descanso, movilidad, yoga
  static const lavender       = Color(0xFFB555A5); // #b555a5 aprox
  static const lavender10     = Color(0xFFF5E8F4);

  /// Verde Menta / Datos — macros, progreso nutricional, proteína, éxito leve
  static const mint           = Color(0xFF64B4C1);
  static const mint10         = Color(0xFFEAF6F8);


  /// Naranja / Power — calorías activas, fuerza, HIIT, intensidad alta
  static const orange         = Color(0xFFFF7C80);
  static const orange10       = Color(0xFFFFEEEE);


  /// Warning — advertencia, campos vacíos, datos incompletos
  static const warning        = Color(0xFFFFB800);

  /// Error / Danger — usuario no encontrado, contraseña inválida, eliminar
  static const error          = Color(0xFFDC2626);
  static const errorSurface   = Color(0xFFFEE8E8);
  static const errorText      = Color(0xFFB01A1A);


  // Texto
  static const textPrimary    = secondary;        // #1C2323 — casi negro
  static const textSecondary  = secondary60;      // gris medio
  static const textHint       = secondary40;      // placeholder, hint
  static const textOnPrimary  = white;            // texto sobre fondo azul

  // Fondos
  static const background     = backgroundAlt;    // fondo general pantallas
  static const surface        = white;            // cards, modales
  static const surfaceVariant = Color(0xFFF0F4F8); // inputs, chips sin selec.

  // Bordes
  static const border         = Color(0xFFE2E8F0);
  static const borderFocus    = primary;

  // Macronutrientes (consistentes en toda la app)
  static const protein        = mint;             // verde menta
  static const carbs          = dataBlue;         // azul data
  static const carbsSurface   = dataBlue10;
  static const fats           = orange;           // naranja/power
  static const fatsSurface    = orange10;

  // Rutinas por categoría
  static const routineStrength  = orange;         // fuerza → naranja
  static const routineCardio    = dataBlue;       // cardio → azul data
  static const routineMobility  = lavender;       // movilidad → lavanda
  static const routineHiit      = error;          // HIIT → rojo intensidad
  static const routineYoga      = mint;           // yoga → verde menta

  // Niveles de rutina
  static const levelBeginner     = success;
  static const levelIntermediate = warning;
  static const levelAdvanced     = error;
}

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme(
      brightness: Brightness.light,
      // Primarios
      primary:          AppColors.primary,
      onPrimary:        AppColors.white,
      primaryContainer: AppColors.primary30,
      onPrimaryContainer: AppColors.primary,
      // Secundarios
      secondary:        AppColors.secondary,
      onSecondary:      AppColors.white,
      secondaryContainer: AppColors.secondary10,
      onSecondaryContainer: AppColors.secondary,
      // Terciarios (lavanda para bienestar)
      tertiary:         AppColors.lavender,
      onTertiary:       AppColors.white,
      tertiaryContainer: AppColors.lavender10,
      onTertiaryContainer: AppColors.lavender,
      // Error
      error:            AppColors.error,
      onError:          AppColors.white,
      errorContainer:   AppColors.errorSurface,
      onErrorContainer: AppColors.errorText,
      surface:          AppColors.surface,
      onSurface:        AppColors.textPrimary,
      surfaceContainerHighest:   AppColors.surfaceVariant,
      onSurfaceVariant: AppColors.textSecondary,
      outline:          AppColors.border,
      outlineVariant:   AppColors.secondary10,
      // Sombras / scrim
      shadow:           AppColors.secondary,
      scrim:            AppColors.secondary,
      inverseSurface:   AppColors.secondary,
      onInverseSurface: AppColors.white,
      inversePrimary:   AppColors.primary30,
    ),

    scaffoldBackgroundColor: AppColors.background,

    // ── AppBar ──
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
      iconTheme: IconThemeData(color: AppColors.textPrimary),
      actionsIconTheme: IconThemeData(color: AppColors.textPrimary),
    ),

    // ── Botón primario ──
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        disabledBackgroundColor: AppColors.primary30,
        disabledForegroundColor: AppColors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
        elevation: 0,
        shadowColor: Colors.transparent,
      ),
    ),

    // ── Botón outlined ──
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary, width: 1.5),
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // ── Botón texto ──
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // ── Cards ──
    cardTheme: CardThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
    ),

    // ── Inputs ──
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceVariant,
      hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 15),
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 15),
      floatingLabelStyle: const TextStyle(color: AppColors.primary, fontSize: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      prefixIconColor: AppColors.textHint,
      suffixIconColor: AppColors.textHint,
    ),

    // ── Bottom Navigation ──
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textHint,
      selectedLabelStyle: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w400,
      ),
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      showSelectedLabels: true,
      showUnselectedLabels: true,
    ),

    // ── Divider ──
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),

    // ── Chip ──
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surfaceVariant,
      selectedColor: AppColors.primary30,
      labelStyle: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      ),
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    ),

    // ── Tab Bar ──
    tabBarTheme: const TabBarThemeData(
      labelColor: AppColors.primary,
      unselectedLabelColor: AppColors.textHint,
      indicatorColor: AppColors.primary,
      indicatorSize: TabBarIndicatorSize.label,
      labelStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
    ),

    // ── Progress Indicator ──
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.border,
      linearMinHeight: 6,
      circularTrackColor: AppColors.border,
    ),

    // ── List Tile ──
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      titleTextStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      ),
      subtitleTextStyle: TextStyle(
        fontSize: 13,
        color: AppColors.textSecondary,
      ),
      iconColor: AppColors.textSecondary,
    ),

    // ── SnackBar (para estados funcionales) ──
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.secondary,
      contentTextStyle: const TextStyle(
        color: AppColors.white,
        fontSize: 14,
      ),
      actionTextColor: AppColors.primary30,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      behavior: SnackBarBehavior.floating,
    ),

    // ── Dialog ──
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      contentTextStyle: const TextStyle(
        fontSize: 14,
        color: AppColors.textSecondary,
        height: 1.5,
      ),
    ),

    // ── FloatingActionButton ──
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      elevation: 2,
      shape: StadiumBorder(),
    ),

    // ── Icon ──
    iconTheme: const IconThemeData(
      color: AppColors.textSecondary,
      size: 24,
    ),
  );
}
