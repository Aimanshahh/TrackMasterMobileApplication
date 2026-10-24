import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:track_master/constants/app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.kAppBackground,
      primaryColor: AppColors.kPrimary,
      fontFamily: 'Mulish',
      colorScheme: const ColorScheme.light(
        primary: AppColors.kPrimary,
        secondary: AppColors.kgreenLight,
        surface: AppColors.kAppBackground,
        error: AppColors.kerror,
        onPrimary: AppColors.kWhite,
        onSecondary: AppColors.kBlack,
        onSurface: AppColors.kBlack,
        onError: AppColors.kWhite,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kBlack,
          fontWeight: FontWeight.w900,
        ),
        displayMedium: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kBlack,
          fontWeight: FontWeight.w800,
        ),
        displaySmall: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kBlack,
          fontWeight: FontWeight.w700,
        ),
        headlineLarge: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kBlack,
          fontWeight: FontWeight.w800,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kBlack,
          fontWeight: FontWeight.w700,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kBlack,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kBlack,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kBlack,
          fontWeight: FontWeight.w600,
        ),
        titleSmall: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kgrey,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kBlack,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kgrey,
        ),
        bodySmall: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kgreydark,
        ),
        labelLarge: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kBlack,
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.kTransparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        iconTheme: IconThemeData(color: AppColors.kBlack),
      ),
      iconTheme: const IconThemeData(color: AppColors.kBlack, size: 26),
      dividerTheme: const DividerThemeData(color: AppColors.kborderGrey),
      cardTheme: CardThemeData(
        color: AppColors.kWhite,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.kAppBackground,
      primaryColor: AppColors.kPrimary,
      fontFamily: 'Mulish',
      colorScheme: const ColorScheme.dark(
        primary: AppColors.kPrimary,
        secondary: AppColors.kgreenLight,
        surface: AppColors.kdimblueColor,
        error: AppColors.kerror,
        onPrimary: AppColors.kWhite,
        onSecondary: AppColors.kWhite,
        onSurface: AppColors.kWhite,
        onError: AppColors.kWhite,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kWhite,
          fontWeight: FontWeight.w900,
        ),
        displayMedium: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kWhite,
          fontWeight: FontWeight.w800,
        ),
        displaySmall: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kWhite,
          fontWeight: FontWeight.w700,
        ),
        headlineLarge: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kWhite,
          fontWeight: FontWeight.w800,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kWhite,
          fontWeight: FontWeight.w700,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kWhite,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kWhite,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kWhite,
          fontWeight: FontWeight.w600,
        ),
        titleSmall: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kgrey,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kWhite,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kgrey,
        ),
        bodySmall: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kgreydark,
        ),
        labelLarge: TextStyle(
          fontFamily: 'Mulish',
          color: AppColors.kWhite,
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.kTransparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
        iconTheme: IconThemeData(color: AppColors.kWhite),
      ),
      iconTheme: const IconThemeData(color: AppColors.kWhite, size: 26),
      dividerTheme: const DividerThemeData(color: AppColors.kborderGrey),
      cardTheme: CardThemeData(
        color: AppColors.kdimblueColor,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
