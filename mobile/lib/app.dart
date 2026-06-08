import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Mengimpor LoginPage
import 'features/auth/presentation/pages/login_page.dart';

class UrBengApp extends StatelessWidget {
  const UrBengApp({super.key});

  static const Color _backgroundColor = Color(0xFF121212);
  static const Color _surfaceColor = Color(0xFF1E1E1E);
  static const Color _accentColor = Color(0xFFB91C1C);
  static const Color _accentDarkColor = Color(0xFF991B1B);
  static const Color _accentLightColor = Color(0xFFFFF1F2);
  static const Color _textColor = Color(0xFFF5F5F5);
  static const Color _mutedTextColor = Color(0xFFCBD5E1);

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = ThemeData.dark(useMaterial3: true).textTheme;

    final textTheme = GoogleFonts.montserratTextTheme(baseTextTheme).apply(
      bodyColor: _textColor,
      displayColor: _textColor,
    );

    const colorScheme = ColorScheme.dark(
      primary: _accentColor,
      onPrimary: Colors.white,
      secondary: _accentDarkColor,
      onSecondary: Colors.white,
      surface: _surfaceColor,
      onSurface: _textColor,
      error: Color(0xFFEF4444),
      onError: Colors.white,
    );

    final theme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _backgroundColor,
      fontFamily: GoogleFonts.montserrat().fontFamily,
      textTheme: textTheme,
      primaryTextTheme: GoogleFonts.montserratTextTheme(
        ThemeData.dark(useMaterial3: true).primaryTextTheme,
      ).apply(
        bodyColor: _textColor,
        displayColor: _textColor,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: _backgroundColor,
        foregroundColor: _textColor,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.montserrat(
          color: _textColor,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),

      dividerColor: Colors.white12,

      cardTheme: const CardThemeData(
        color: _surfaceColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _surfaceColor,
        hintStyle: GoogleFonts.montserrat(
          color: Colors.white54,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        labelStyle: GoogleFonts.montserrat(
          color: Colors.white70,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        helperStyle: GoogleFonts.montserrat(
          color: _mutedTextColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        errorStyle: GoogleFonts.montserrat(
          color: const Color(0xFFEF4444),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: _mutedTextColor,
        suffixIconColor: _mutedTextColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.white10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: _accentColor,
            width: 1.4,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Color(0xFFEF4444),
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Color(0xFFEF4444),
            width: 1.4,
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _accentColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 54),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.montserrat(
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _accentColor,
          side: const BorderSide(
            color: _accentColor,
            width: 1.2,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.montserrat(
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _accentColor,
          textStyle: GoogleFonts.montserrat(
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: _surfaceColor,
        indicatorColor: _accentColor.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.montserrat(
              color: _accentColor,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            );
          }

          return GoogleFonts.montserrat(
            color: Colors.white54,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(
              color: _accentColor,
              size: 26,
            );
          }

          return const IconThemeData(
            color: Colors.white54,
            size: 24,
          );
        }),
      ),

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: _surfaceColor,
        selectedItemColor: _accentColor,
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        elevation: 12,
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: _accentColor,
        foregroundColor: Colors.white,
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: _accentColor,
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: _surfaceColor,
        contentTextStyle: GoogleFonts.montserrat(
          color: _textColor,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: _accentLightColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: _surfaceColor,
        titleTextStyle: GoogleFonts.montserrat(
          color: _textColor,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
        contentTextStyle: GoogleFonts.montserrat(
          color: _mutedTextColor,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
      ),
    );

    return MaterialApp(
      title: 'UrBeng',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: theme,
      darkTheme: theme,
      home: const LoginPage(),
    );
  }
}