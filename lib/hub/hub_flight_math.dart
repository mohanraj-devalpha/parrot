import 'dart:math' as math;
import 'dart:ui';

/// Maximum allowed bank tilt in radians (±15°).
const double kMaxBankRadians = 15.0 * math.pi / 180.0;

/// Computes Vidi's bank tilt in radians from a path tangent [vector].
///
/// Always clamped to `[-15°, +15°]` so Vidi never appears sideways or upside
/// down, even on vertical or doubling-back sections of the journey map.
double computeBankAngle(Offset vector) {
  if (vector == Offset.zero) return 0.0;
  final slope = math.atan2(vector.dy, vector.dx.abs());
  final signedTilt = vector.dx < 0 ? -slope : slope;
  return signedTilt.clamp(-kMaxBankRadians, kMaxBankRadians);
}

/// Determines whether Vidi should face right from a path tangent [vector],
/// preserving [fallback] when horizontal movement is negligible.
bool computeFacingRight(Offset vector, {bool fallback = true}) {
  if (vector.dx.abs() < 1e-4) return fallback;
  return vector.dx > 0;
}

/// Sampled point along a [Path] segment.
class HubFlightSample {
  const HubFlightSample({
    required this.position,
    required this.bankAngle,
    required this.facingRight,
  });

  final Offset position;
  final double bankAngle;
  final bool facingRight;
}

/// Samples [metric] at normalized progress `t` in `[0, 1]` between
/// [startDistance] and [endDistance].
HubFlightSample samplePathSegment(
  PathMetric metric, {
  required double startDistance,
  required double endDistance,
  required double t,
  bool currentFacingRight = true,
}) {
  final clampedT = t.clamp(0.0, 1.0);
  final distance =
      lerpDouble(startDistance, endDistance, clampedT) ?? endDistance;
  final tangent = metric.getTangentForOffset(
    distance.clamp(0.0, metric.length),
  );
  if (tangent == null) {
    return HubFlightSample(
      position: Offset.zero,
      bankAngle: 0.0,
      facingRight: currentFacingRight,
    );
  }
  return HubFlightSample(
    position: tangent.position,
    bankAngle: computeBankAngle(tangent.vector),
    facingRight: computeFacingRight(
      tangent.vector,
      fallback: currentFacingRight,
    ),
  );
}

/// Builds the winding journey-map [Path] through normalized node positions,
/// including a steep doubling-back curve between Spelling and Letter
/// Identification.
Path buildJourneyMapPath(List<Offset> nodePoints) {
  final path = Path();
  if (nodePoints.isEmpty) return path;
  path.moveTo(nodePoints.first.dx, nodePoints.first.dy);
  for (var i = 0; i < nodePoints.length - 1; i++) {
    final p0 = nodePoints[i];
    final p1 = nodePoints[i + 1];
    final midY = (p0.dy + p1.dy) / 2;
    // S-curve control points create a pronounced snake / doubling-back bend.
    path.cubicTo(
      p0.dx,
      midY,
      p1.dx,
      midY,
      p1.dx,
      p1.dy,
    );
  }
  return path;
}
