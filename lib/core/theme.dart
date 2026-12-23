import 'package:flutter/material.dart';

import 'palette.dart';

/// Distances used across the app.
abstract final class Gap {
  static const xs = 4.0, s = 8.0, m = 12.0, l = 16.0, xl = 24.0, xxl = 36.0;
}

/// The house shape: three round corners and one tight one, like a lobe.
BorderRadius lobe([double r = 18]) => BorderRadius.only(
    topLeft: Radius.circular(r),
    topRight: Radius.circular(r),
    bottomRight: Radius.circular(r),
    bottomLeft: Radius.circular(r * .28));

abstract final class Motion {
  static const quick = Duration(milliseconds: 200);
  static const normal = Duration(milliseconds: 320);
  static const slow = Duration(milliseconds: 520);
}

bool reduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

const displayFont = 'YesevaOne';
const bodyFont = 'AlbertSans';

ThemeData buildTheme(Palette c) {
  TextStyle body(double size, FontWeight w, [Color? color]) => TextStyle(
      fontFamily: bodyFont,
      fontSize: size,
      fontWeight: w,
      height: 1.38,
      letterSpacing: 0,
      color: color ?? c.text);
  TextStyle display(double size) => TextStyle(
      fontFamily: displayFont,
      fontSize: size,
      height: 1.14,
      letterSpacing: 0,
      color: c.text);
  final shape = RoundedRectangleBorder(borderRadius: lobe(16));
  OutlineInputBorder field(Color color, [double width = 1.4]) =>
      OutlineInputBorder(
          borderRadius: lobe(14),
          borderSide: BorderSide(color: color, width: width));
  final error = readable(const Color(0xFFB3261E), [c.page, c.card], 4.5);
  final brightness = c.isDark ? Brightness.dark : Brightness.light;
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: bodyFont,
    scaffoldBackgroundColor: c.page,
    splashFactory: InkRipple.splashFactory,
    splashColor: c.text.withValues(alpha: .08),
    highlightColor: Colors.transparent,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.accent,
      onSecondary: c.onAccent,
      surface: c.card,
      onSurface: c.text,
      error: error,
      onError: Colors.white,
      outline: c.line,
    ),
    extensions: [c],
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: _RiseTransition(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: _RiseTransition(),
      TargetPlatform.windows: _RiseTransition(),
      TargetPlatform.linux: _RiseTransition(),
    }),
    textTheme: TextTheme(
      displaySmall: display(34),
      headlineMedium: display(28),
      headlineSmall: display(22),
      titleLarge: display(18),
      titleMedium: body(16, FontWeight.w600),
      titleSmall: body(14, FontWeight.w600),
      bodyLarge: body(16, FontWeight.w400),
      bodyMedium: body(15, FontWeight.w400),
      bodySmall: body(13, FontWeight.w500, c.textSoft),
      labelLarge: body(15, FontWeight.w600),
      labelSmall: body(12, FontWeight.w600),
    ),
    dividerTheme: DividerThemeData(color: c.line, thickness: 1.2, space: 1.2),
    textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accent,
        selectionHandleColor: c.accent,
        selectionColor: c.accent.withValues(alpha: .28)),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            minimumSize: const Size(64, 52),
            padding: const EdgeInsets.symmetric(horizontal: 22),
            shape: shape,
            backgroundColor: c.primary,
            foregroundColor: c.onPrimary,
            disabledBackgroundColor: c.line,
            disabledForegroundColor: c.textSoft,
            textStyle: body(15.5, FontWeight.w600))),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
            minimumSize: const Size(64, 52),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            shape: shape,
            foregroundColor: c.text,
            side: BorderSide(color: c.text, width: 1.4),
            textStyle: body(15.5, FontWeight.w600))),
    textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            shape: shape,
            foregroundColor: c.text,
            disabledForegroundColor: c.textSoft,
            textStyle: body(15, FontWeight.w600))),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card,
      labelStyle: body(15, FontWeight.w500, c.textSoft),
      errorStyle: body(13, FontWeight.w500, error),
      errorMaxLines: 2,
      counterStyle: body(12, FontWeight.w500, c.textSoft),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: field(c.line),
      enabledBorder: field(c.line),
      focusedBorder: field(c.accent, 2),
      errorBorder: field(error),
      focusedErrorBorder: field(error, 2),
    ),
    dialogTheme: DialogThemeData(
        backgroundColor: c.page,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: lobe(26)),
        titleTextStyle: display(22)),
    snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: c.primary,
        contentTextStyle: body(15, FontWeight.w500, c.onPrimary),
        actionTextColor: c.onPrimary,
        shape: shape),
    tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: c.primary, borderRadius: lobe(10)),
        textStyle: body(13, FontWeight.w500, c.onPrimary)),
  );
}

/// Pages rise a little and fade in, like the tabs do.
class _RiseTransition extends PageTransitionsBuilder {
  const _RiseTransition();

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context,
      Animation<double> animation, Animation<double> other, Widget child) {
    if (reduceMotion(context)) return child;
    final t = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
        opacity: t,
        child: SlideTransition(
            position:
                Tween(begin: const Offset(0, .04), end: Offset.zero).animate(t),
            child: child));
  }
}
