import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;

/// Cream design system tokens (same values as the web dashboard).
class C {
  static const canvas = Color(0xFFF4F2EE);
  static const card = Color(0xFFFFFFFF);
  static const fill = Color(0xFFF3F2EF);
  static const fill2 = Color(0xFFF7F6F3);
  static const hover = Color(0xFFFAF8F5);
  static const ink = Color(0xFF14161C);
  static const ink2 = Color(0xFF374151);
  static const ink3 = Color(0xFF4B5563);
  static const ink4 = Color(0xFF6B7280);
  static const ink5 = Color(0xFF9AA0A8);
  static const lineControl = Color(0xFFE3E0DA);
  static const lineCard = Color(0xFFE8E5DF);
  static const lineDivider = Color(0xFFEEEBE6);
  static const lineRow = Color(0xFFF0EEEA);
  static const lineStrong = Color(0xFFD6D2CA);
  static const ok = Color(0xFF0F766E);
  static const okBg = Color(0xFFE8F5EE);
  static const okDot = Color(0xFF22A06B);
  static const warn = Color(0xFF8A5A00);
  static const warnBg = Color(0xFFFDF3DC);
  static const amber = Color(0xFFE8A317);
  static const bad = Color(0xFFB42318);
  static const badFill = Color(0xFFD92D20);
  static const badBg = Color(0xFFFDF0EE);
  static const info = Color(0xFF2F5FD0);
  static const infoBg = Color(0xFFEEF3FF);
  static const infoLine = Color(0xFFCFDCFB);
  static const purple = Color(0xFF6D3FC7);
  static const purpleBg = Color(0xFFF5F0FF);
  static const blue = Color(0xFF3B6FE0);
  static const teal = Color(0xFF0F8A7A);
  static const tealSoft = Color(0xFF5FB0A6);
  static const violet = Color(0xFF7C4DDB);
  static const orange = Color(0xFFE8590C);
  static const dotOff = Color(0xFFEBE8E2);

  static const darkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF4A4A52), Color(0xFF1B1B20), Color(0xFF0D0D11)],
    stops: [0, .52, 1],
  );

  static List<BoxShadow> soft = [
    BoxShadow(color: const Color(0xFF14161C).withOpacity(.04), blurRadius: 2, offset: const Offset(0, 1)),
  ];
  static List<BoxShadow> lifted = [
    BoxShadow(color: const Color(0xFF14161C).withOpacity(.16), blurRadius: 36, spreadRadius: -12, offset: const Offset(0, 18)),
  ];
}

bool isAr(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';

/// Text styles that pick the right family for the current language.
class Ty {
  static TextStyle ui(BuildContext c, double size,
      {FontWeight w = FontWeight.w400, Color color = C.ink, double? h, double ls = 0}) {
    final ar = isAr(c);
    return TextStyle(
      fontFamily: ar ? 'PlexArabic' : 'Bricolage',
      fontFamilyFallback: ar ? const ['Bricolage'] : const ['PlexArabic'],
      fontSize: size,
      fontWeight: w,
      color: color,
      height: h,
      letterSpacing: ar ? 0 : ls,
    );
  }

  static TextStyle head(BuildContext c, double size, {Color color = C.ink, FontWeight w = FontWeight.w500, double? h}) {
    final ar = isAr(c);
    return TextStyle(
      fontFamily: ar ? 'NaskhArabic' : 'Newsreader',
      fontFamilyFallback: ar ? const ['Newsreader', 'PlexArabic'] : const ['NaskhArabic', 'PlexArabic'],
      fontSize: ar ? size * .86 : size,
      fontWeight: ar ? FontWeight.w700 : w,
      color: color,
      height: h ?? (ar ? 1.35 : 1.1),
      letterSpacing: ar ? 0 : -size * .02,
    );
  }

  /// Numbers always use the Latin serif so figures line up in both languages.
  static TextStyle num(double size, {Color color = C.ink, FontWeight w = FontWeight.w500}) => TextStyle(
        fontFamily: 'Newsreader',
        fontFamilyFallback: const ['PlexArabic'],
        fontSize: size,
        fontWeight: w,
        color: color,
        height: 1.05,
        letterSpacing: -size * .02,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle hand(BuildContext c, double size, {Color color = C.ink2}) => TextStyle(
        fontFamily: isAr(c) ? 'NaskhArabic' : 'Caveat',
        fontSize: isAr(c) ? size * .8 : size,
        fontWeight: isAr(c) ? FontWeight.w700 : FontWeight.w600,
        color: color,
        height: 1.1,
      );
}

ThemeData creamTheme(Locale l) {
  final ar = l.languageCode == 'ar';
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: C.canvas,
    fontFamily: ar ? 'PlexArabic' : 'Bricolage',
    colorScheme: ColorScheme.fromSeed(seedColor: C.ink, primary: C.ink, surface: C.card, brightness: Brightness.light),
    splashFactory: InkSparkle.splashFactory,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: C.ink,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentTextStyle: TextStyle(fontFamily: ar ? 'PlexArabic' : 'Bricolage', color: Colors.white, fontSize: 14),
      actionTextColor: const Color(0xFF9FE3CF),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}
