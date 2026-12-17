import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Kolomi's design tokens. One brand colour (a deep bank green), warm neutrals,
/// and a single amber used only for locked money.
class K {
  static const brand = Color(0xFF0B5D44);
  static const brandDeep = Color(0xFF07402F);
  static const brandInk = Color(0xFF052C20);
  static const brandTint = Color(0xFFE3EFE9);
  static const brandGlow = Color(0xFF7FD3AE); // only on dark green surfaces

  static const ink = Color(0xFF121714);
  static const ink2 = Color(0xFF3A413D);
  static const muted = Color(0xFF6B726E);
  static const faint = Color(0xFF9AA19D);
  static const line = Color(0xFFE4E1D8);
  static const paper = Color(0xFFF5F3EE);
  static const surface = Color(0xFFFFFFFF);

  static const amber = Color(0xFF9A5B00);
  static const amberTint = Color(0xFFF8EDD9);
  static const red = Color(0xFFB3261E);

  static const r = 18.0; // large surfaces
  static const rs = 12.0; // small tiles and rows

  /// Headings and the big balance: Fraunces, a serif with some warmth.
  static TextStyle serif(double size, {FontWeight weight = FontWeight.w500, Color color = ink, double? height}) =>
      GoogleFonts.fraunces(fontSize: size, fontWeight: weight, color: color, height: height ?? 1.1, letterSpacing: -0.4);

  /// Everything else: IBM Plex Sans, whose digits are all the same width, so money lines up.
  static TextStyle sans(double size, {FontWeight weight = FontWeight.w400, Color color = ink, double? height, double spacing = 0}) =>
      GoogleFonts.ibmPlexSans(fontSize: size, fontWeight: weight, color: color, height: height, letterSpacing: spacing);

  /// Small uppercase labels above numbers.
  static TextStyle label({Color color = muted}) => sans(11, weight: FontWeight.w600, color: color, spacing: 0.9);
}

ThemeData kolomiTheme() {
  final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
  final text = GoogleFonts.ibmPlexSansTextTheme(base.textTheme).apply(bodyColor: K.ink, displayColor: K.ink);
  const transitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
    },
  );
  return base.copyWith(
    scaffoldBackgroundColor: K.paper,
    colorScheme: ColorScheme.fromSeed(seedColor: K.brand, primary: K.brand, onPrimary: Colors.white, surface: K.surface, onSurface: K.ink, error: K.red),
    textTheme: text,
    pageTransitionsTheme: transitions,
    appBarTheme: AppBarTheme(
      backgroundColor: K.paper,
      surfaceTintColor: Colors.transparent,
      foregroundColor: K.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: K.serif(22),
    ),
    dividerTheme: const DividerThemeData(color: K.line, thickness: 1, space: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: K.brand,
        foregroundColor: Colors.white,
        disabledBackgroundColor: K.line,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(K.rs)),
        textStyle: K.sans(16, weight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: K.ink,
        minimumSize: const Size.fromHeight(50),
        side: const BorderSide(color: K.line, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(K.rs)),
        textStyle: K.sans(15, weight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: K.brand, textStyle: K.sans(14, weight: FontWeight.w600))),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: K.surface,
      labelStyle: K.sans(14, color: K.muted),
      hintStyle: K.sans(15, color: K.faint),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(K.rs), borderSide: const BorderSide(color: K.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(K.rs), borderSide: const BorderSide(color: K.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(K.rs), borderSide: const BorderSide(color: K.brand, width: 1.6)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: K.paper,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: K.line,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: K.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(K.r)),
      titleTextStyle: K.serif(22),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: K.ink,
      contentTextStyle: K.sans(14, color: Colors.white, weight: FontWeight.w500),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(K.rs)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: K.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: K.brandTint,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => K.sans(11.5, weight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500, color: s.contains(WidgetState.selected) ? K.ink : K.muted),
      ),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? K.brand : K.muted, size: 23)),
    ),
  );
}

/// A flat white surface with a hairline border. Most of the app's blocks sit on this.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = K.r, this.color = K.surface, this.border = true});
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;
  final bool border;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius), border: border ? Border.all(color: K.line) : null),
    child: child,
  );
}
