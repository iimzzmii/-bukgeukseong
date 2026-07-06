import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../theme/app_colors.dart';

/// 깊은 밤하늘 배경. 대부분의 별은 고정된 은은한 빛으로 머물고,
/// 그중 5개만 2~3초 간격으로 천천히 반짝인다.
/// 반짝이는 별은 메뉴 텍스트와 겹치지 않도록 화면 상단 여백에만 둔다.
class StarlitBackground extends StatelessWidget {
  const StarlitBackground({super.key, required this.child, this.staticStarCount = 34});

  final Widget child;
  final int staticStarCount;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.background),
        Positioned.fill(
          child: IgnorePointer(
            child: _StarField(staticStarCount: staticStarCount),
          ),
        ),
        child,
      ],
    );
  }
}

class _StarField extends StatefulWidget {
  const _StarField({required this.staticStarCount});

  final int staticStarCount;

  @override
  State<_StarField> createState() => _StarFieldState();
}

class _StarFieldState extends State<_StarField> with SingleTickerProviderStateMixin {
  // 텍스트/메뉴 영역과 충분히 떨어진 화면 상단 여백에만 배치한다.
  static const List<Offset> _twinklePositions = [
    Offset(0.12, 0.10),
    Offset(0.30, 0.17),
    Offset(0.50, 0.09),
    Offset(0.68, 0.16),
    Offset(0.88, 0.11),
  ];

  late final Ticker _ticker;
  late final List<_StaticStar> _staticStars;
  late final List<_TwinkleStar> _twinkleStars;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    final random = Random(7);

    _staticStars = List.generate(widget.staticStarCount, (_) {
      return _StaticStar(
        dx: random.nextDouble(),
        dy: random.nextDouble(),
        size: 1 + random.nextDouble() * 1.4,
        alpha: 0.25 + random.nextDouble() * 0.3,
      );
    });

    _twinkleStars = _twinklePositions.map((position) {
      return _TwinkleStar(
        dx: position.dx,
        dy: position.dy,
        size: 1.6 + random.nextDouble() * 1.0,
        phase: random.nextDouble() * 2 * pi,
        periodSeconds: 2.2 + random.nextDouble() * 0.8,
      );
    }).toList();

    _ticker = createTicker((elapsed) => setState(() => _elapsed = elapsed))..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StarPainter(
        staticStars: _staticStars,
        twinkleStars: _twinkleStars,
        elapsedSeconds: _elapsed.inMicroseconds / Duration.microsecondsPerSecond,
      ),
    );
  }
}

class _StaticStar {
  _StaticStar({required this.dx, required this.dy, required this.size, required this.alpha});

  final double dx;
  final double dy;
  final double size;
  final double alpha;
}

class _TwinkleStar {
  _TwinkleStar({
    required this.dx,
    required this.dy,
    required this.size,
    required this.phase,
    required this.periodSeconds,
  });

  final double dx;
  final double dy;
  final double size;
  final double phase;
  final double periodSeconds;
}

class _StarPainter extends CustomPainter {
  _StarPainter({
    required this.staticStars,
    required this.twinkleStars,
    required this.elapsedSeconds,
  });

  final List<_StaticStar> staticStars;
  final List<_TwinkleStar> twinkleStars;
  final double elapsedSeconds;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    for (final star in staticStars) {
      paint.color = AppColors.accent.withValues(alpha: star.alpha);
      canvas.drawCircle(Offset(star.dx * size.width, star.dy * size.height), star.size, paint);
    }

    for (final star in twinkleStars) {
      final cycle = 0.5 + 0.5 * sin(2 * pi * elapsedSeconds / star.periodSeconds + star.phase);
      final alpha = (0.3 + 0.65 * cycle).clamp(0.0, 1.0);
      paint.color = AppColors.accent.withValues(alpha: alpha);
      canvas.drawCircle(Offset(star.dx * size.width, star.dy * size.height), star.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) => true;
}
