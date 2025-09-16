import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  Color get white => Colors.white;
  Color get black => const Color(0xFF0A0A0A);
  Color get primaryColor => const Color(0xFF006FB4);
  Color get snackBg => primaryColor;
  Color shimmerHighlight = Colors.grey.withOpacity(0.3);
  Color shimmerBaseColor = Colors.black38;

  Color get accentColor => Colors.amber;
  Color get nearlyWhite => const Color(0xFFFEFEFE);
  Color get grey => const Color(0xFF565555);
  Color get nearlyBlack => Colors.black54;

  TextStyle get regularTxt => GoogleFonts.roboto(
      color: Colors.black, fontSize: 14.sp, fontWeight: FontWeight.w400);
  TextStyle get mediumTxt => GoogleFonts.roboto(
      color: Colors.black, fontSize: 14.sp, fontWeight: FontWeight.w500);
  TextStyle get semiBoldTxt => GoogleFonts.roboto(
      color: Colors.black, fontSize: 18.sp, fontWeight: FontWeight.w600);
  TextStyle get boldTxt => GoogleFonts.roboto(
      color: Colors.black, fontSize: 20.sp, fontWeight: FontWeight.w700);

  InputDecoration get formDeco => InputDecoration(
      hintStyle: regularTxt.copyWith(fontSize: 14.sp, color: grey),
      filled: true,
      fillColor: Colors.grey.withOpacity(.3),
      border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(12.r)),
      focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: primaryColor,
          ),
          borderRadius: BorderRadius.circular(12.r)),
      errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: Colors.red,
          ),
          borderRadius: BorderRadius.circular(12.r)),
      contentPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h));

  ButtonStyle get priBtnStyle => ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return Colors.grey.shade400; // Disabled background
          }
          return primaryColor; // Active background
        }),
        foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return Colors.white70; // Disabled text/icon color
          }
          return Colors.white; // Active text/icon color
        }),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
      );

  double get kBtnHeight => 33.h;
  EdgeInsets get screenPadding => EdgeInsets.all(16.w);
  ScrollPhysics bouncingPhysics =
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  AppTheme();
}
