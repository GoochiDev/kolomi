import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Kolomi brand colours, the same ones used in the explainer video.
class K {
  static const leaf = Color(0xFF1FA56B); // Kolomi green
  static const leafDark = Color(0xFF16804F);
  static const sun = Color(0xFFFFC93C); // warm yellow
  static const coral = Color(0xFFF2785C);
  static const ink = Color(0xFF1B1B1F);
  static const cream = Color(0xFFFFF6E8);
  static const paper = Color(0xFFFFFDF8);
  static const muted = Color(0xFF6E6A63);
  static const line = Color(0xFFEADFCB);

  static const radius = 24.0;

  /// Phones draw emoji with their own system font; this name only helps where none is set.
  static const emojiFallback = ['Noto Color Emoji'];

  static TextStyle display(double size, {Color color = ink, FontWeight weight = FontWeight.w700}) =>
      GoogleFonts.fredoka(fontSize: size, fontWeight: weight, color: color, height: 1.1).copyWith(fontFamilyFallback: emojiFallback);
}

ThemeData kolomiTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: K.leaf,
      primary: K.leaf,
      secondary: K.sun,
      tertiary: K.coral,
      surface: K.cream,
      onSurface: K.ink,
    ),
    scaffoldBackgroundColor: K.cream,
  );
  final text = GoogleFonts.nunitoTextTheme(base.textTheme)
      .apply(bodyColor: K.ink, displayColor: K.ink, fontFamilyFallback: K.emojiFallback);
  return base.copyWith(
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: K.cream,
      foregroundColor: K.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: K.display(24),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: K.leaf,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(56),
        shape: const StadiumBorder(),
        textStyle: GoogleFonts.nunito(fontSize: 17, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: K.ink,
        minimumSize: const Size.fromHeight(56),
        shape: const StadiumBorder(),
        side: const BorderSide(color: K.ink, width: 2),
        textStyle: GoogleFonts.nunito(fontSize: 17, fontWeight: FontWeight.w800),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: K.paper,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: K.line, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: K.line, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: K.leaf, width: 2.5),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: K.cream,
      showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: K.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

/// A soft, rounded card with the thick outline from the explainer's flat style.
class KCard extends StatelessWidget {
  const KCard({super.key, required this.child, this.color = K.paper, this.padding = const EdgeInsets.all(20), this.onTap});
  final Widget child;
  final Color color;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        // Soft tints are blended onto paper so the drop shadow never shows through.
        color: Color.alphaBlend(color, K.paper),
        borderRadius: BorderRadius.circular(K.radius),
        border: Border.all(color: K.ink, width: 2),
        boxShadow: const [BoxShadow(color: K.ink, offset: Offset(0, 4))],
      ),
      child: child,
    );
    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: card);
  }
}
