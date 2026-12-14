import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'vidi_pose.dart';

/// Fallback placeholder parrot rendered when `assets/rive/vidi.riv` is absent.
///
/// Uses the exact palette from the reference Vidi artwork and displays the
/// current [pose] as a small debug label so all flows can be tested before the
/// Rive rig is delivered.
class VidiPlaceholder extends StatefulWidget {
  const VidiPlaceholder({
    super.key,
    required this.pose,
    required this.count,
    required this.facingRight,
    required this.size,
    required this.animate,
    this.showDebugLabel = true,
  });

  final VidiPose pose;
  final int count;
  final bool facingRight;
  final double size;
  final bool animate;
  final bool showDebugLabel;

  @override
  State<VidiPlaceholder> createState() => _VidiPlaceholderState();
}

class _VidiPlaceholderState extends State<VidiPlaceholder>
    with SingleTickerProviderStateMixin {
  AnimationController? _bobController;

  @override
  void initState() {
    super.initState();
    _syncBobTicker();
  }

  @override
  void didUpdateWidget(VidiPlaceholder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncBobTicker();
    }
  }

  void _syncBobTicker() {
    if (widget.animate) {
      _bobController ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1400),
      )..repeat(reverse: true);
    } else {
      _bobController?.dispose();
      _bobController = null;
    }
  }

  @override
  void dispose() {
    _bobController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.pose == VidiPose.countingDown
        ? '${widget.pose.name}(${widget.count == 0 ? 'Go' : widget.count})'
        : widget.pose.name;

    Widget parrot = CustomPaint(
      size: Size.square(widget.size),
      painter: _VidiParrotPainter(
        pose: widget.pose,
        count: widget.count,
        facingRight: widget.facingRight,
      ),
    );

    if (_bobController != null) {
      parrot = AnimatedBuilder(
        animation: _bobController!,
        builder: (context, child) {
          final dy = math.sin(_bobController!.value * math.pi) *
              (widget.size * 0.03).clamp(1.0, 6.0);
          return Transform.translate(
            offset: Offset(0, -dy),
            child: child,
          );
        },
        child: parrot,
      );
    }

    if (!widget.showDebugLabel) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: parrot,
      );
    }

    return SizedBox(
      width: widget.size,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: widget.size, height: widget.size, child: parrot),
          if (widget.size >= 40)
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: (widget.size * 0.11).clamp(8.0, 12.0),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _VidiParrotPainter extends CustomPainter {
  _VidiParrotPainter({
    required this.pose,
    required this.count,
    required this.facingRight,
  });

  final VidiPose pose;
  final int count;
  final bool facingRight;

  static const _bodyGreen = Color(0xFF69D193);
  static const _bodyDarkGreen = Color(0xFF39A96B);
  static const _bellyWhite = Color(0xFFFFFFFF);
  static const _beakYellow = Color(0xFFFFCC00);
  static const _beakShadow = Color(0xFFF0A500);
  static const _mouthDark = Color(0xFF641E0A);
  static const _tongueRed = Color(0xFFE63946);
  static const _crestOrange = Color(0xFFFF5A1F);
  static const _crestGold = Color(0xFFFFC300);
  static const _wingBlue = Color(0xFF1982C4);
  static const _wingYellow = Color(0xFFFFD100);
  static const _wingOrange = Color(0xFFFF9F1C);
  static const _footOrange = Color(0xFFFF9F1C);
  static const _cheekPink = Color(0xFFF7A1B5);
  static const _irisBlue = Color(0xFF0077CC);
  static const _browGreen = Color(0xFF1E5E3E);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final cx = size.width / 2;
    final cy = size.height / 2;

    canvas.save();
    if (!facingRight) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    // Crest feathers (top)
    _drawCrest(canvas, cx, cy, s);

    // Wings (behind body)
    _drawWings(canvas, cx, cy, s);

    // Orange feet
    _drawFeet(canvas, cx, cy, s);

    // Body + white belly
    final bodyRect = Rect.fromCenter(
      center: Offset(cx, cy + s * 0.19),
      width: s * 0.44,
      height: s * 0.40,
    );
    canvas.drawOval(bodyRect, Paint()..color = _bodyDarkGreen);
    canvas.drawOval(
      bodyRect.deflate(s * 0.02),
      Paint()..color = _bodyGreen,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + s * 0.21),
        width: s * 0.28,
        height: s * 0.28,
      ),
      Paint()..color = _bellyWhite,
    );

    // Head
    final headCenter = Offset(cx, cy - s * 0.08);
    canvas.drawCircle(headCenter, s * 0.27, Paint()..color = _bodyGreen);

    // Small green tuft next to crest
    final tuftPaint = Paint()..color = _bodyGreen;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - s * 0.11, cy - s * 0.34),
        width: s * 0.09,
        height: s * 0.06,
      ),
      tuftPaint,
    );

    // Pink cheeks
    final cheekPaint = Paint()..color = _cheekPink;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - s * 0.17, cy + s * 0.01),
        width: s * 0.08,
        height: s * 0.05,
      ),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + s * 0.17, cy + s * 0.01),
        width: s * 0.08,
        height: s * 0.05,
      ),
      cheekPaint,
    );

    // Eyes
    _drawEye(canvas, Offset(cx - s * 0.13, cy - s * 0.10), s);
    _drawEye(canvas, Offset(cx + s * 0.13, cy - s * 0.10), s);

    // Beak
    _drawBeak(canvas, Offset(cx, cy - s * 0.02), s);

    // Small pose cue (book for reading, feather for givingFeather)
    if (pose == VidiPose.reading) {
      _drawBook(canvas, Offset(cx, cy + s * 0.24), s);
    } else if (pose == VidiPose.givingFeather) {
      _drawHeldFeather(canvas, Offset(cx + s * 0.28, cy + s * 0.05), s);
    }

    canvas.restore();
  }

  void _drawCrest(Canvas canvas, double cx, double cy, double s) {
    canvas.save();
    canvas.translate(cx + s * 0.02, cy - s * 0.34);
    canvas.rotate(0.2);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: s * 0.11, height: s * 0.22),
      Paint()..color = _crestOrange,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(cx + s * 0.09, cy - s * 0.32);
    canvas.rotate(0.55);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: s * 0.08, height: s * 0.17),
      Paint()..color = _crestGold,
    );
    canvas.restore();
  }

  void _drawWings(Canvas canvas, double cx, double cy, double s) {
    final raised = pose == VidiPose.celebrating ||
        pose == VidiPose.takeOff ||
        pose == VidiPose.flyingLoop ||
        pose == VidiPose.hovering ||
        pose == VidiPose.encouraging;
    final wingLift = raised ? -0.45 : 0.15;

    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(cx + side * s * 0.20, cy + s * 0.14);
      final extraAngle = (side > 0 &&
              (pose == VidiPose.wavingHello ||
                  pose == VidiPose.wavingGoodbye ||
                  pose == VidiPose.pointing))
          ? -0.65
          : 0.0;
      canvas.rotate(side * (-wingLift) + extraAngle);

      // Yellow outer tips
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * s * 0.16, -s * 0.03),
          width: s * 0.22,
          height: s * 0.12,
        ),
        Paint()..color = _wingYellow,
      );
      // Orange lower feather
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * s * 0.14, s * 0.06),
          width: s * 0.18,
          height: s * 0.08,
        ),
        Paint()..color = _wingOrange,
      );
      // Blue mid-wing
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * s * 0.11, s * 0.03),
          width: s * 0.18,
          height: s * 0.10,
        ),
        Paint()..color = _wingBlue,
      );
      // Green shoulder
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * s * 0.07, -s * 0.02),
          width: s * 0.18,
          height: s * 0.10,
        ),
        Paint()..color = _bodyGreen,
      );

      canvas.restore();
    }
  }

  void _drawFeet(Canvas canvas, double cx, double cy, double s) {
    final footPaint = Paint()..color = _footOrange;
    for (final side in [-1.0, 1.0]) {
      final fx = cx + side * s * 0.10;
      final fy = cy + s * 0.40;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(fx, fy),
            width: s * 0.12,
            height: s * 0.05,
          ),
          Radius.circular(s * 0.03),
        ),
        footPaint,
      );
    }
  }

  void _drawEye(Canvas canvas, Offset center, double s) {
    // Eyebrow
    canvas.drawArc(
      Rect.fromCenter(
        center: center.translate(0, -s * 0.09),
        width: s * 0.10,
        height: s * 0.05,
      ),
      math.pi * 1.1,
      math.pi * 0.8,
      false,
      Paint()
        ..color = _browGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = (s * 0.02).clamp(1.0, 4.0)
        ..strokeCap = StrokeCap.round,
    );

    // Resting pose has closed eyes
    if (pose == VidiPose.resting) {
      canvas.drawArc(
        Rect.fromCenter(center: center, width: s * 0.13, height: s * 0.06),
        0,
        math.pi,
        false,
        Paint()
          ..color = _browGreen
          ..style = PaintingStyle.stroke
          ..strokeWidth = (s * 0.02).clamp(1.0, 4.0)
          ..strokeCap = StrokeCap.round,
      );
      return;
    }

    canvas.drawCircle(center, s * 0.08, Paint()..color = _bellyWhite);
    canvas.drawCircle(center, s * 0.058, Paint()..color = _irisBlue);
    canvas.drawCircle(center, s * 0.042, Paint()..color = const Color(0xFF0A192F));
    canvas.drawCircle(
      center.translate(-s * 0.018, -s * 0.018),
      s * 0.016,
      Paint()..color = _bellyWhite,
    );
  }

  void _drawBeak(Canvas canvas, Offset center, double s) {
    final openMouth = pose == VidiPose.talking ||
        pose == VidiPose.celebrating ||
        pose == VidiPose.wavingHello;

    // Lower beak / open mouth
    if (openMouth) {
      canvas.drawOval(
        Rect.fromCenter(
          center: center.translate(0, s * 0.04),
          width: s * 0.10,
          height: s * 0.10,
        ),
        Paint()..color = _beakShadow,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: center.translate(0, s * 0.04),
          width: s * 0.08,
          height: s * 0.075,
        ),
        Paint()..color = _mouthDark,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: center.translate(0, s * 0.055),
          width: s * 0.045,
          height: s * 0.03,
        ),
        Paint()..color = _tongueRed,
      );
    }

    // Upper beak
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: s * 0.12,
        height: s * 0.09,
      ),
      Paint()..color = _beakYellow,
    );
  }

  void _drawBook(Canvas canvas, Offset center, double s) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: s * 0.22, height: s * 0.13),
        Radius.circular(s * 0.02),
      ),
      Paint()..color = const Color(0xFF1982C4),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: s * 0.19, height: s * 0.10),
        Radius.circular(s * 0.015),
      ),
      Paint()..color = _bellyWhite,
    );
  }

  void _drawHeldFeather(Canvas canvas, Offset center, double s) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.4);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: s * 0.06, height: s * 0.16),
      Paint()..color = _wingYellow,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_VidiParrotPainter oldDelegate) =>
      oldDelegate.pose != pose ||
      oldDelegate.count != count ||
      oldDelegate.facingRight != facingRight;
}
