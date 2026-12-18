import 'package:flutter/material.dart';

class A2Colors {
  static const Color primary = Color(0xFF1B4332);
  static const Color primaryMedium = Color(0xFF2D6A4F);
  static const Color primaryLight = Color(0xFF52B788);
  static const Color surfaceGreen = Color(0xFFE8F5EE);

  static const Color accentOrange = Color(0xFFE76F51);
  static const Color amber = Color(0xFFF4A261);

  static const Color background = Color(0xFFF7FAF8);
  static const Color cardBg = Colors.white;
  static const Color border = Color(0xFFE2EDE6);

  static const Color textDark = Color(0xFF162A1F);
  static const Color textGrey = Color(0xFF4C6856);
  static const Color textHint = Color(0xFF8BA696);
}

class A2Theme {
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: A2Colors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: A2Colors.primaryMedium,
          primary: A2Colors.primaryMedium,
          secondary: A2Colors.primaryLight,
          surface: A2Colors.background,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: A2Colors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            letterSpacing: 0.2,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        cardTheme: CardThemeData(
          color: A2Colors.cardBg,
          elevation: 1.5,
          shadowColor: const Color(0x141B4332),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: A2Colors.border, width: 1),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: A2Colors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: A2Colors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: A2Colors.primaryMedium, width: 1.6),
          ),
          labelStyle: const TextStyle(color: A2Colors.textGrey, fontSize: 14),
          hintStyle: const TextStyle(color: A2Colors.textHint, fontSize: 14),
          prefixIconColor: A2Colors.primaryMedium,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: A2Colors.primaryMedium,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: A2Colors.primaryMedium,
          unselectedItemColor: A2Colors.textHint,
          type: BottomNavigationBarType.fixed,
          elevation: 10,
          selectedLabelStyle: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
}
