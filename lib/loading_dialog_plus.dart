import 'dart:math';

import 'package:flutter/material.dart';

enum LoadingDialogType { dots, circular, bars }

class LoadingDialog {
  late BuildContext _dialogContext;
  bool _isShowing = false;

  final BuildContext buildContext;
  final String? loadingMessage;
  final Color backgroundColor;
  final Color barrierColor;
  final bool barrierDismissible;
  final double width;
  final double height;
  final double textSize;
  final Color textColor;
  final double padding;
  final double elevation;
  final double radius;
  final Color dotColor;
  final int dotCount;
  final LoadingDialogType type;
  final bool showBackground; // NEW: whether to show background

  LoadingDialog({
    required this.buildContext,
    this.loadingMessage,
    this.backgroundColor = Colors.white,
    this.barrierColor = Colors.black54,
    this.barrierDismissible = true,
    this.width = 95,
    this.height = 95,
    this.textSize = 16.0,
    this.textColor = Colors.black54,
    this.padding = 12.0,
    this.elevation = 4.0,
    this.radius = 12.0,
    this.dotColor = Colors.blue,
    this.dotCount = 6,
    this.type = LoadingDialogType.dots,
    this.showBackground = true, // default true
  });

  bool isShowing() => _isShowing;

  void show() {
    if (_isShowing) return;
    _isShowing = true;

    showGeneralDialog(
      context: buildContext,
      barrierLabel: 'Dismiss',
      barrierDismissible: barrierDismissible,
      barrierColor: showBackground ? barrierColor : Colors.transparent,
      transitionDuration: const Duration(milliseconds: 150),
      transitionBuilder: _buildDialogTransition,
      pageBuilder: (context, animation, secondaryAnimation) {
        _dialogContext = context;

        return Center(
          child: Material(
            color: Colors.transparent,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: width,
              height: height,
              decoration: showBackground
                  ? BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(radius),
                    )
                  : null,
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildIndicatorByType(),
                  if (loadingMessage != null &&
                      loadingMessage!.isNotEmpty &&
                      showBackground)
                    Padding(
                      padding: EdgeInsets.only(top: padding),
                      child: Text(
                        loadingMessage!,
                        style: TextStyle(color: textColor, fontSize: textSize),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void hide() {
    if (_isShowing) {
      _isShowing = false;
      Navigator.of(_dialogContext).pop();
    }
  }

  Widget _buildIndicatorByType() {
    switch (type) {
      case LoadingDialogType.circular:
        return SizedBox(
          width: 50,
          height: 50,
          child: CircularProgressIndicator(strokeWidth: 4, color: dotColor),
        );
      case LoadingDialogType.bars:
        return SizedBox(
          width: 60,
          height: 60,
          child: _SpinningSegments(segmentCount: dotCount, color: dotColor),
        );
      case LoadingDialogType.dots:
      default:
        return SizedBox(
          width: 60,
          height: 60,
          child: _RotatingDots(dotCount: dotCount, color: dotColor),
        );
    }
  }
}

Widget _buildDialogTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  return FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
    child: child,
  );
}

/// ---------------- ROTATING DOTS ----------------
class _RotatingDots extends StatefulWidget {
  final int dotCount;
  final Color color;
  const _RotatingDots({super.key, required this.dotCount, required this.color});

  @override
  State<_RotatingDots> createState() => _RotatingDotsState();
}

class _RotatingDotsState extends State<_RotatingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return CustomPaint(
          painter: _DotPainter(
            dotCount: widget.dotCount,
            color: widget.color,
            animationValue: _controller.value,
          ),
        );
      },
    );
  }
}

class _DotPainter extends CustomPainter {
  final int dotCount;
  final Color color;
  final double animationValue;

  _DotPainter({
    required this.dotCount,
    required this.color,
    this.animationValue = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final circleRadius = size.width / 2 - (6 + dotCount * 0.5);
    final dotRadius = max(3.0, 12.0 / sqrt(dotCount));

    for (int i = 0; i < dotCount; i++) {
      final angle = 2 * pi * i / dotCount + 2 * pi * animationValue;
      final dx = center.dx + circleRadius * cos(angle);
      final dy = center.dy + circleRadius * sin(angle);

      final paint = Paint()
        ..color = color.withOpacity(
          (sin(2 * pi * animationValue + i) * 0.5 + 0.5),
        );

      canvas.drawCircle(Offset(dx, dy), dotRadius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DotPainter oldDelegate) => true;
}

/// ---------------- SPINNING BARS ----------------
class _SpinningSegments extends StatefulWidget {
  final int segmentCount;
  final Color color;

  const _SpinningSegments({
    super.key,
    required this.segmentCount,
    required this.color,
  });

  @override
  State<_SpinningSegments> createState() => _SpinningSegmentsState();
}

class _SpinningSegmentsState extends State<_SpinningSegments>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return CustomPaint(
          painter: _SegmentPainter(
            animationValue: _controller.value,
            segmentCount: widget.segmentCount,
            color: widget.color,
          ),
        );
      },
    );
  }
}

class _SegmentPainter extends CustomPainter {
  final double animationValue;
  final int segmentCount;
  final Color color;

  _SegmentPainter({
    required this.animationValue,
    required this.segmentCount,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final segmentHeight = size.width * 0.2;
    final segmentWidth = size.width * 0.08;
    final radius = size.width / 2 - segmentHeight;

    for (int i = 0; i < segmentCount; i++) {
      final angle = 2 * pi * i / segmentCount + 2 * pi * animationValue;
      final fade = 0.3 + 0.7 * ((i / segmentCount + animationValue) % 1.0);

      final paint = Paint()
        ..color = color.withOpacity(fade)
        ..strokeCap = StrokeCap.round
        ..strokeWidth = segmentWidth;

      final x1 = center.dx + radius * cos(angle);
      final y1 = center.dy + radius * sin(angle);
      final x2 = center.dx + (radius + segmentHeight) * cos(angle);
      final y2 = center.dy + (radius + segmentHeight) * sin(angle);

      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentPainter oldDelegate) => true;
}
