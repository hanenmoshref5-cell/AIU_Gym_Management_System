import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: 'Roboto',

        // ── Color Scheme ──────────────────────────────────────
        colorScheme: const ColorScheme.dark(
          primary:      AppColors.primary,
          secondary:    AppColors.accent,
          surface:      AppColors.surface,
          error:        AppColors.error,
          onPrimary:    Colors.black,
          onSecondary:  Colors.black,
          onSurface:    AppColors.textPrimary,
          onError:      Colors.white,
        ),

        // ── Scaffold ──────────────────────────────────────────
        scaffoldBackgroundColor: AppColors.background,

        // ── AppBar ────────────────────────────────────────────
        appBarTheme: const AppBarTheme(
          backgroundColor:  AppColors.surface,
          foregroundColor:  AppColors.textPrimary,
          elevation:        0,
          centerTitle:      false,
          titleTextStyle: TextStyle(
            color:      AppColors.textPrimary,
            fontSize:   20,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
          iconTheme: IconThemeData(color: AppColors.textPrimary),
        ),

        // ── Card ──────────────────────────────────────────────
        cardTheme: CardThemeData(
          color:        AppColors.surface,
          elevation:    0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.surfaceBorder, width: 1),
          ),
        ),

        // ── Input Decoration ──────────────────────────────────
        inputDecorationTheme: InputDecorationTheme(
          filled:      true,
          fillColor:   AppColors.surfaceLight,
          hintStyle:   const TextStyle(color: AppColors.textHint, fontSize: 14),
          labelStyle:  const TextStyle(color: AppColors.textSecondary),
          prefixIconColor: AppColors.textSecondary,
          suffixIconColor: AppColors.textSecondary,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.surfaceBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.surfaceBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.error),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.error, width: 2),
          ),
        ),

        // ── ElevatedButton ────────────────────────────────────
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor:  AppColors.primary,
            foregroundColor:  Colors.black,
            elevation:        0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize:   15,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ),

        // ── TextButton ────────────────────────────────────────
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            textStyle: const TextStyle(
              fontSize:   14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // ── OutlinedButton ────────────────────────────────────
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        // ── Chip ──────────────────────────────────────────────
        chipTheme: ChipThemeData(
          backgroundColor:  AppColors.surfaceLight,
          selectedColor:    AppColors.primary.withOpacity(0.2),
          labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          side: const BorderSide(color: AppColors.surfaceBorder),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),

        // ── Drawer ────────────────────────────────────────────
        drawerTheme: const DrawerThemeData(
          backgroundColor: AppColors.surface,
          elevation: 0,
        ),

        // ── Divider ───────────────────────────────────────────
        dividerTheme: const DividerThemeData(
          color:     AppColors.surfaceBorder,
          thickness: 1,
          space:     1,
        ),

        // ── Text ──────────────────────────────────────────────
        textTheme: const TextTheme(
          displayLarge:  TextStyle(color: AppColors.textPrimary,   fontSize: 32, fontWeight: FontWeight.w800),
          displayMedium: TextStyle(color: AppColors.textPrimary,   fontSize: 28, fontWeight: FontWeight.w700),
          displaySmall:  TextStyle(color: AppColors.textPrimary,   fontSize: 24, fontWeight: FontWeight.w700),
          headlineLarge: TextStyle(color: AppColors.textPrimary,   fontSize: 22, fontWeight: FontWeight.w700),
          headlineMedium:TextStyle(color: AppColors.textPrimary,   fontSize: 20, fontWeight: FontWeight.w600),
          headlineSmall: TextStyle(color: AppColors.textPrimary,   fontSize: 18, fontWeight: FontWeight.w600),
          titleLarge:    TextStyle(color: AppColors.textPrimary,   fontSize: 16, fontWeight: FontWeight.w600),
          titleMedium:   TextStyle(color: AppColors.textPrimary,   fontSize: 15, fontWeight: FontWeight.w500),
          titleSmall:    TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w500),
          bodyLarge:     TextStyle(color: AppColors.textPrimary,   fontSize: 15),
          bodyMedium:    TextStyle(color: AppColors.textSecondary, fontSize: 14),
          bodySmall:     TextStyle(color: AppColors.textHint,      fontSize: 12),
          labelLarge:    TextStyle(color: AppColors.textPrimary,   fontSize: 14, fontWeight: FontWeight.w600),
          labelMedium:   TextStyle(color: AppColors.textSecondary, fontSize: 13),
          labelSmall:    TextStyle(color: AppColors.textHint,      fontSize: 11),
        ),

        // ── FloatingActionButton ──────────────────────────────
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.black,
          elevation:       4,
          shape: CircleBorder(),
        ),

        // ── BottomSheet ───────────────────────────────────────
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor:    AppColors.surface,
          modalBackgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
        ),

        // ── SnackBar ──────────────────────────────────────────
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.surfaceLight,
          contentTextStyle: const TextStyle(color: AppColors.textPrimary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          behavior: SnackBarBehavior.floating,
        ),

        // ── Dialog ────────────────────────────────────────────
        dialogTheme: DialogThemeData(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          titleTextStyle: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),

        // ── ListTile ──────────────────────────────────────────
        listTileTheme: const ListTileThemeData(
          iconColor:   AppColors.textSecondary,
          textColor:   AppColors.textPrimary,
          tileColor:   Colors.transparent,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        ),

        // ── Switch ────────────────────────────────────────────
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textHint,
          ),
          trackColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? AppColors.primary.withOpacity(0.3)
                : AppColors.surfaceBorder,
          ),
        ),

        // ── TabBar ────────────────────────────────────────────
        tabBarTheme: const TabBarThemeData(
          labelColor:         AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor:     AppColors.primary,
          indicatorSize:      TabBarIndicatorSize.tab,
          labelStyle:   TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          unselectedLabelStyle: TextStyle(fontSize: 14),
        ),

        // ── IconButton ────────────────────────────────────────
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
          ),
        ),
      );
}
