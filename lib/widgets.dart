import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'models.dart';

bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color panelColor(BuildContext c) => isDark(c) ? const Color(0xFF151E31) : Colors.white;
Color mutedText(BuildContext c) => isDark(c) ? Colors.white60 : Colors.black54;
Color lineColor(BuildContext c) => isDark(c) ? Colors.white10 : Colors.black12;

LinearGradient grad(List<Color> cs) =>
    LinearGradient(colors: cs, begin: Alignment.topRight, end: Alignment.bottomLeft);

void toast(BuildContext c, String m) {
  ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));
}

const weekdays = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
const weekdaysShort = ['إث', 'ثل', 'أر', 'خم', 'جم', 'سب', 'أح'];
const months = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
];

class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final Gradient? gradient;
  final VoidCallback? onTap;
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.only(bottom: 14),
    this.gradient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(24);
    return Padding(
      padding: margin,
      child: Material(
        color: Colors.transparent,
        borderRadius: r,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            color: panelColor(context),
            gradient: gradient,
            borderRadius: r,
            border: gradient == null ? Border.all(color: lineColor(context)) : null,
            boxShadow: isDark(context)
                ? null
                : [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 6))],
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Color> colors;
  final IconData icon;
  final Widget? trailing;
  final Widget? bottom;
  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.icon,
    this.trailing,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors, begin: Alignment.topRight, end: Alignment.bottomLeft),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                        Text(subtitle,
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9), fontSize: 13)),
                      ],
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
              if (bottom != null) ...[const SizedBox(height: 16), bottom!],
            ],
          ),
        ),
      ),
    );
  }
}

class Ring extends StatelessWidget {
  final double value;
  final List<Color> colors;
  final double size;
  final double stroke;
  final Widget? child;
  const Ring({
    super.key,
    required this.value,
    required this.colors,
    this.size = 80,
    this.stroke = 9,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: cd(value, 0.0, 1.0)),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (c, v, _) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(v, colors, stroke, dark),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double v;
  final List<Color> colors;
  final double stroke;
  final bool dark;
  _RingPainter(this.v, this.colors, this.stroke, this.dark);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = (size.width - stroke) / 2;
    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = dark ? Colors.white12 : Colors.black12;
    canvas.drawCircle(center, r, bg);
    if (v <= 0) return;
    final cs = colors.length == 1 ? [colors.first, colors.first] : colors;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: cs,
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawArc(Rect.fromCircle(center: center, radius: r), -math.pi / 2, 2 * math.pi * v, false, p);
  }

  @override
  bool shouldRepaint(covariant _RingPainter o) => o.v != v || o.dark != dark;
}

class GButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback? onTap;
  final List<Color> colors;
  final bool small;
  const GButton(this.text, {super.key, this.icon, this.onTap, this.colors = gBtn, this.small = false});

  static const gBtn = [Color(0xFF00C48C), Color(0xFF1677D2)];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: onTap == null ? null : grad(colors),
          color: onTap == null ? Colors.grey : null,
          borderRadius: BorderRadius.circular(16),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: small ? 12 : 18, vertical: small ? 8 : 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: small ? 16 : 20),
                  const SizedBox(width: 6),
                ],
                Text(text,
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: small ? 12.5 : 14.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final IconData? icon;
  const SectionTitle(this.text, {super.key, this.icon});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
        child: Row(children: [
          if (icon != null) ...[Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 8)],
          Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        ]),
      );
}

class MiniBars extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final double maxV;
  final List<Color> colors;
  final double height;
  const MiniBars({
    super.key,
    required this.values,
    required this.labels,
    required this.maxV,
    required this.colors,
    this.height = 90,
  });

  @override
  Widget build(BuildContext context) {
    final m = maxV <= 0 ? 1.0 : maxV;
    return SizedBox(
      height: height + 46,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(values[i] >= 1000 ? '${(values[i] / 1000).toStringAsFixed(1)}k' : values[i].round().toString(),
                      style: TextStyle(fontSize: 10, color: mutedText(context))),
                  const SizedBox(height: 4),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: cd(values[i] / m, 0.03, 1.0)),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (c, v, _) => Container(
                      height: height * v,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: colors, begin: Alignment.topCenter, end: Alignment.bottomCenter),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(labels[i], style: TextStyle(fontSize: 11, color: mutedText(context))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class Badge3 extends StatelessWidget {
  final int kind; // 1 مناسب 2 خلاف 3 تجنب
  const Badge3(this.kind, {super.key});
  @override
  Widget build(BuildContext context) {
    final data = {
      1: ['مناسب', const Color(0xFF1FBF75)],
      2: ['فيه خلاف', const Color(0xFFFFA726)],
      3: ['تجنّب', const Color(0xFFFF5252)],
    }[kind];
    if (data == null) return const SizedBox.shrink();
    final c = data[1] as Color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(20)),
      child: Text(data[0] as String, style: TextStyle(color: c, fontSize: 11.5, fontWeight: FontWeight.w800)),
    );
  }
}
