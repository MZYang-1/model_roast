import 'package:flutter/material.dart';

/// 漫画锐评风配色：高饱和撞色 + 粗黑描边 + 硬阴影。
class ComicColors {
  static const ink = Color(0xFF111111);
  static const paper = Color(0xFFFFF8E7);
  static const yellow = Color(0xFFFFD60A);
  static const pink = Color(0xFFFF4D8D);
  static const cyan = Color(0xFF2EC4F1);
  static const green = Color(0xFF3DDC84);
  static const orange = Color(0xFFFF9500);
  static const purple = Color(0xFF9B5DE5);
  static const red = Color(0xFFFF3B30);
  static const white = Colors.white;

  static const accents = [yellow, pink, cyan, green, orange, purple];
}

class ComicTheme {
  static ThemeData build() {
    const ink = ComicColors.ink;
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: ComicColors.paper,
      colorScheme: const ColorScheme.light(
        primary: ink,
        onPrimary: ComicColors.white,
        secondary: ComicColors.pink,
        onSecondary: ComicColors.white,
        surface: ComicColors.white,
        onSurface: ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: ComicColors.paper,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontWeight: FontWeight.w900, color: ink),
        titleMedium: TextStyle(fontWeight: FontWeight.w800, color: ink),
        bodyLarge: TextStyle(color: ink, fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(color: ink, fontWeight: FontWeight.w500),
      ),
      dividerColor: ink,
      splashFactory: InkRipple.splashFactory,
    );
  }
}

/// 漫画风容器：粗黑描边 + 硬偏移阴影。
class ComicBox extends StatelessWidget {
  final Widget child;
  final Color color;
  final double borderWidth;
  final double radius;
  final double shadowOffset;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const ComicBox({
    super.key,
    required this.child,
    this.color = ComicColors.white,
    this.borderWidth = 3,
    this.radius = 14,
    this.shadowOffset = 5,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: ComicColors.ink, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: ComicColors.ink,
            offset: Offset(shadowOffset, shadowOffset),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return content;
    return GestureDetector(onTap: onTap, child: content);
  }
}

/// 漫画风按钮：按下时阴影收拢，产生「压下去」的手感。
class ComicButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final Color textColor;
  final double fontSize;
  final EdgeInsetsGeometry padding;
  final Widget? leading;

  const ComicButton({
    super.key,
    required this.label,
    this.onTap,
    this.color = ComicColors.yellow,
    this.textColor = ComicColors.ink,
    this.fontSize = 18,
    this.padding = const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
    this.leading,
  });

  @override
  State<ComicButton> createState() => _ComicButtonState();
}

class _ComicButtonState extends State<ComicButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final offset = _down ? 1.0 : 5.0;
    return GestureDetector(
      onTapDown: widget.onTap == null
          ? null
          : (_) => setState(() => _down = true),
      onTapUp: widget.onTap == null
          ? null
          : (_) => setState(() => _down = false),
      onTapCancel: widget.onTap == null
          ? null
          : () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(_down ? 4 : 0, _down ? 4 : 0, 0),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.onTap == null
              ? widget.color.withValues(alpha: 0.5)
              : widget.color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ComicColors.ink, width: 3),
          boxShadow: [
            BoxShadow(color: ComicColors.ink, offset: Offset(offset, offset)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.leading != null) ...[
              widget.leading!,
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                widget.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: widget.textColor,
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 倾斜的贴纸标签，用来做「夯」「顶级」之类的角标。
class Sticker extends StatelessWidget {
  final String text;
  final Color color;
  final double rotate;
  final double fontSize;

  const Sticker({
    super.key,
    required this.text,
    this.color = ComicColors.yellow,
    this.rotate = -0.06,
    this.fontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: ComicColors.ink, width: 2.5),
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(color: ComicColors.ink, offset: Offset(3, 3)),
          ],
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            color: ComicColors.ink,
          ),
        ),
      ),
    );
  }
}

/// 漫画网点背景，铺在页面底部增加质感。
class HalftoneBackground extends StatelessWidget {
  final Widget child;

  const HalftoneBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: _HalftonePainter())),
        child,
      ],
    );
  }
}

class _HalftonePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = ComicColors.ink.withValues(alpha: 0.05);
    const step = 18.0;
    for (double y = 0; y < size.height; y += step) {
      for (double x = 0; x < size.width; x += step) {
        final r = 1.0 + (y / size.height) * 2.6;
        canvas.drawCircle(Offset(x, y), r, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
