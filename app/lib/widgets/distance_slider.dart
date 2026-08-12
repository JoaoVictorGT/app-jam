import 'package:flutter/material.dart';

/// Slider de distância com bolinha em gradiente, estilo "cards de swipe".
class DistanceSlider extends StatelessWidget {
  const DistanceSlider({
    super.key,
    required this.valueKm,
    required this.minKm,
    required this.maxKm,
    required this.onChanged,
    this.onChangeEnd,
  });

  final double valueKm;
  final double minKm;
  final double maxKm;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 4,
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.primary.withValues(alpha: 0.15),
        overlayColor: scheme.primary.withValues(alpha: 0.15),
        thumbShape: _GradientSliderThumbShape(
          gradientColors: [scheme.primary, scheme.tertiary],
        ),
      ),
      child: Slider(
        value: valueKm.clamp(minKm, maxKm),
        min: minKm,
        max: maxKm,
        onChanged: onChanged,
        onChangeEnd: onChangeEnd,
      ),
    );
  }
}

class _GradientSliderThumbShape extends SliderComponentShape {
  const _GradientSliderThumbShape({required this.gradientColors});

  final List<Color> gradientColors;
  static const double radius = 12;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => Size.fromRadius(radius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawShadow(Path()..addOval(rect), Colors.black, 3, true);

    final gradientPaint = Paint()
      ..shader = SweepGradient(colors: gradientColors).createShader(rect);
    canvas.drawCircle(center, radius, gradientPaint);

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius, borderPaint);
  }
}
