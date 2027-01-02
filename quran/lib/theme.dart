import 'package:flutter/material.dart';

/// Colours and text styles from the approved screen design.
class C {
  static const bg = Color(0xFFFBF8F1);
  static const kidsBg = Color(0xFFF4F1E6);
  static const green = Color(0xFF0F3D3E);
  static const gold = Color(0xFFC8963E);
  static const goldDark = Color(0xFFA8762A);
  static const goldSoft = Color(0xFFE6C48A);
  static const ink = Color(0xFF16201F);
  static const muted = Color(0xFF6B7573);
  static const navOff = Color(0xFF8A9391);
  static const line = Color(0xFFEBE3D2);
  static const sand = Color(0xFFEFE8D8);
  static const sandSoft = Color(0xFFF3ECDC);
  static const paper = Color(0xFFFFFDF7);
  static const paperLine = Color(0xFFE8DCC0);
  static const paperInner = Color(0xFFFBF3E2);
  static const titleBox = Color(0xFFF6ECD6);
  static const titleLine = Color(0xFFD9C49A);
  static const mint = Color(0xFFE3EFE9);
  static const mintInk = Color(0xFF3D6B5C);
  static const onGreenSoft = Color(0xFFC9D8D4);
  static const pick = Color(0xFFF3E3BF);
  static const red = Color(0xFFB4533A);
  static const redSoft = Color(0xFFF6E3DC);
}

const quranFont = 'AmiriQuran';

ThemeData appTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Tajawal',
    scaffoldBackgroundColor: C.bg,
    colorScheme: ColorScheme.fromSeed(seedColor: C.green, primary: C.green, secondary: C.gold, surface: C.bg),
    splashFactory: InkRipple.splashFactory,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: C.ink, displayColor: C.ink),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: C.bg, showDragHandle: true),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating, backgroundColor: C.green),
  );
}

/// A white rounded card with the design's thin sand border.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = 18, this.color = Colors.white, this.onTap, this.border = C.line});
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;
  final Color? border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Material(
      color: color,
      shape: RoundedRectangleBorder(borderRadius: r, side: border == null ? BorderSide.none : BorderSide(color: border!)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

/// Small rounded square button used in the top bars (back, font size).
class SquareButton extends StatelessWidget {
  const SquareButton({super.key, required this.child, required this.onTap, this.width = 38});
  final Widget child;
  final VoidCallback onTap;
  final double width;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: 38,
        child: Panel(padding: EdgeInsets.zero, radius: 12, onTap: onTap, child: Center(child: child)),
      );
}

class BackButtonSquare extends StatelessWidget {
  const BackButtonSquare({super.key});
  @override
  Widget build(BuildContext context) => SquareButton(
        onTap: () => Navigator.of(context).maybePop(),
        child: const Icon(Icons.chevron_right, color: C.green, size: 24),
      );
}

/// A choice chip in the design's style: green when picked, white otherwise.
class Choice extends StatelessWidget {
  const Choice({super.key, required this.label, required this.on, required this.onTap});
  final String label;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: on ? C.green : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: on ? C.green : C.line)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: on ? C.bg : C.green)),
          ),
        ),
      );
}

/// Full-width main action button.
class BigButton extends StatelessWidget {
  const BigButton({super.key, required this.label, required this.onTap, this.color = C.green, this.textColor = C.bg, this.outline = false});
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final Color textColor;
  final bool outline;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 52,
        child: Material(
          color: outline ? Colors.transparent : color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: outline ? BorderSide(color: color, width: 1.4) : BorderSide.none),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Center(child: Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: outline ? color : textColor))),
          ),
        ),
      );
}
