import 'package:app/src/core/color/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    // A transparent app bar is otherwise taken for a dark one.
    appBarTheme: const AppBarTheme(
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    fontFamily: 'Roboto',
    primaryColor: AppColors.primaryColor,
    scaffoldBackgroundColor: AppColors.primarySecondaryColor,
    textTheme: TextTheme(
      bodyMedium: TextStyle(
        color: AppColors.lightTextColor,
        fontSize: 18.sp,
        fontWeight: FontWeight.w400,
        fontFamily: 'Roboto',
      ),
      bodyLarge: TextStyle(
        color: AppColors.lightTextColor,
        fontSize: 22.sp,
        fontWeight: FontWeight.w500,
        fontFamily: 'Roboto',
      ),
      bodySmall: TextStyle(
        color: AppColors.lightTextColor,
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        fontFamily: 'Roboto',
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    // A transparent app bar is otherwise taken for a dark one.
    appBarTheme: const AppBarTheme(
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    fontFamily: 'Roboto',
    primaryColor: AppColors.darkPrimaryColor,
    scaffoldBackgroundColor: AppColors.darkPrimaryColor,
    textTheme: TextTheme(
      bodyMedium: TextStyle(
        color: AppColors.primaryColor,
        fontSize: 18.sp,
        fontWeight: FontWeight.w400,
        fontFamily: 'Roboto',
      ),
      bodyLarge: TextStyle(
        color: AppColors.primaryColor,
        fontSize: 22.sp,
        fontWeight: FontWeight.w500,
        fontFamily: 'Roboto',
      ),
      bodySmall: TextStyle(
        color: AppColors.primaryColor,
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        fontFamily: 'Roboto',
      ),
    ),
  );
}
