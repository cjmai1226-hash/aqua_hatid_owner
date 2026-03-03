import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF129E9B);
  static const Color backgroundWhite = Color(0xFFF5F6F8);
  static const Color inputBackground = Color(0xFFF3F4F6);
  static const Color textDark = Color(0xFF0F2343);
  static const Color textGrey = Color(0xFF8A94A6);
  static const Color textWhite = Colors.white;
  static const Color iconColor = Color(0xFFC5CCD7);
}

class AppTextStyles {
  static TextStyle get headerTitle => GoogleFonts.plusJakartaSans(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textWhite,
  );

  static TextStyle get headerSubtitle => GoogleFonts.plusJakartaSans(
    fontSize: 14,
    color: AppColors.textWhite,
    fontWeight: FontWeight.w400,
  );

  static TextStyle get title => GoogleFonts.plusJakartaSans(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );

  static TextStyle get subtitle =>
      GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textGrey);

  static TextStyle get inputText =>
      GoogleFonts.plusJakartaSans(fontSize: 16, color: AppColors.textDark);

  static TextStyle get hintText =>
      GoogleFonts.plusJakartaSans(fontSize: 16, color: AppColors.textGrey);

  static TextStyle get buttonText => GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static TextStyle get linkText => GoogleFonts.plusJakartaSans(
    fontWeight: FontWeight.w600,
    color: AppColors.primaryBlue,
    decoration: TextDecoration.underline,
  );
}

class AppComponentStyles {
  static ButtonStyle get primaryButtonStyle => ElevatedButton.styleFrom(
    backgroundColor: AppColors.primaryBlue,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    elevation: 6,
    shadowColor: AppColors.primaryBlue.withValues(alpha: 0.25),
  );

  static InputDecoration inputDecoration({
    required String hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: AppColors.textGrey, fontSize: 16),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: _inputBorder,
      enabledBorder: _inputBorder,
      focusedBorder: _focusedInputBorder,
    );
  }

  static BoxDecoration get headerIconButtonDecoration => BoxDecoration(
    color: Colors.white.withValues(alpha: 0.2),
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1),
  );

  static BoxDecoration elevatedCardDecoration({
    double radius = 16,
    Color color = Colors.white,
    Color borderColor = AppColors.textGrey,
    double borderOpacity = 0.1,
    double shadowOpacity = 0.03,
    double blurRadius = 12,
    Offset offset = const Offset(0, 4),
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor.withValues(alpha: borderOpacity)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: shadowOpacity),
          blurRadius: blurRadius,
          offset: offset,
        ),
      ],
    );
  }

  static BoxDecoration headerGlassDecoration({
    double radius = 12,
    double alpha = 0.2,
    double borderAlpha = 0.3,
  }) {
    return BoxDecoration(
      color: Colors.white.withValues(alpha: alpha),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white.withValues(alpha: borderAlpha)),
    );
  }

  static BoxDecoration pillOutlineDecoration({
    Color backgroundColor = Colors.white,
    Color borderColor = AppColors.textGrey,
    double borderOpacity = 0.1,
  }) {
    return BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: borderColor.withValues(alpha: borderOpacity)),
    );
  }

  static BoxDecoration tintedPillDecoration({
    required Color color,
    double opacity = 0.1,
  }) {
    return BoxDecoration(
      color: color.withValues(alpha: opacity),
      borderRadius: BorderRadius.circular(999),
    );
  }

  static BoxDecoration iconContainerDecoration({
    required Color color,
    double opacity = 0.1,
    double radius = 12,
  }) {
    return BoxDecoration(
      color: color.withValues(alpha: opacity),
      borderRadius: BorderRadius.circular(radius),
    );
  }

  static OutlineInputBorder get _inputBorder => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide.none,
  );

  static const OutlineInputBorder _focusedInputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
    borderSide: BorderSide(color: AppColors.primaryBlue, width: 1.5),
  );
}
