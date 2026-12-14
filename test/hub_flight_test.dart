import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:special_vidhya_vidi/hub/hub_flight_math.dart';
import 'package:special_vidhya_vidi/hub/journey_map_hub.dart';
import 'package:special_vidhya_vidi/vidi/vidi.dart';

void main() {
  group('Hub flight banking math', () {
    test('clamps bank angle within +/-15 degrees even on steep doubling-back paths', () {
      const maxRad = 15.0 * math.pi / 180.0;
      final testVectors = [
        const Offset(100, 0),
        const Offset(10, 500), // steep down-right
        const Offset(-10, -500), // steep up-left (doubling back)
        const Offset(-200, 300), // doubling back down-left
        const Offset(0, 100), // vertical down
        const Offset(0, -100), // vertical up
      ];

      for (final v in testVectors) {
        final angle = computeBankAngle(v);
        expect(angle.abs(), lessThanOrEqualTo(maxRad + 1e-9));
      }

      // Sample every 1% of the full snake path including Spelling -> Letter ID.
      final path = buildJourneyMapPath(
        JourneyMapHub.defaultNodes
            .map((n) => Offset(n.relativePosition.dx * 360, n.relativePosition.dy * 600))
            .toList(),
      );
      for (final metric in path.computeMetrics()) {
        for (var i = 0; i <= 100; i++) {
          final sample = samplePathSegment(
            metric,
            startDistance: 0,
            endDistance: metric.length,
            t: i / 100,
          );
          expect(sample.bankAngle.abs(), lessThanOrEqualTo(maxRad + 1e-9));
        }
      }
    });
  });

  group('JourneyMapHub widget', () {
    testWidgets('primary button stays tappable during flight and tap skips to end state', (tester) async {
      VidiAssetCache.reset();
      final controller = VidiController();
      addTearDown(controller.dispose);
      var primaryTappedDuringFlight = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JourneyMapHub(
              controller: controller,
              onStartActivity: () => primaryTappedDuringFlight = true,
            ),
          ),
        ),
      );
      await tester.pump();

      final hubState = tester.state<JourneyMapHubState>(
        find.byType(JourneyMapHub),
      );
      expect(controller.pose, VidiPose.perched);
      expect(hubState.featherCount, 0);

      // Start post-activity flight chain.
      hubState.playPostActivityChain();
      await tester.pump(const Duration(milliseconds: 50));
      expect(hubState.isAnimatingSequence, isTrue);
      expect(controller.pose, VidiPose.celebrating);

      // Primary button MUST remain tappable while flight sequence plays.
      await tester.tap(find.text('Start Mic Check'));
      await tester.pump();
      expect(primaryTappedDuringFlight, isTrue);

      // Tapping the hub skips straight to the end state.
      hubState.skipToEndState();
      await tester.pump();

      expect(hubState.isAnimatingSequence, isFalse);
      expect(controller.pose, VidiPose.perched);
      expect(hubState.currentNodeIndex, 1);
      expect(hubState.featherCount, 1);
    });

    testWidgets('reduce motion jumps straight to end state on post-activity chain', (tester) async {
      VidiAssetCache.reset();
      final controller = VidiController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: JourneyMapHub(controller: controller),
            ),
          ),
        ),
      );
      await tester.pump();

      final hubState = tester.state<JourneyMapHubState>(
        find.byType(JourneyMapHub),
      );
      await hubState.playPostActivityChain();
      await tester.pump();

      expect(hubState.isAnimatingSequence, isFalse);
      expect(controller.pose, VidiPose.perched);
      expect(hubState.currentNodeIndex, 1);
      expect(hubState.featherCount, 1);
    });
  });
}
