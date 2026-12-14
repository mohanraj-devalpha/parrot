import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:special_vidhya_vidi/vidi/vidi.dart';

void main() {
  group('VidiPose', () {
    test('has all 20 poses in exact brief order', () {
      expect(
        VidiPose.values.map((e) => e.name).toList(),
        equals([
          'idle',
          'wavingHello',
          'talking',
          'listening',
          'countingDown',
          'thinking',
          'didntCatchThat',
          'encouraging',
          'celebrating',
          'pointing',
          'resting',
          'wavingGoodbye',
          'reading',
          'somethingWentWrong',
          'perched',
          'takeOff',
          'flyingLoop',
          'hovering',
          'landing',
          'givingFeather',
        ]),
      );
    });
  });

  group('VidiController', () {
    test('event-style methods update pose and count without any score/correctness state', () {
      final controller = VidiController();
      addTearDown(controller.dispose);

      expect(controller.pose, VidiPose.idle);
      expect(controller.count, 3);
      expect(controller.facingRight, isTrue);

      controller.greet();
      expect(controller.pose, VidiPose.wavingHello);

      controller.talk();
      expect(controller.pose, VidiPose.talking);

      controller.listen();
      expect(controller.pose, VidiPose.listening);

      controller.countdown(2);
      expect(controller.pose, VidiPose.countingDown);
      expect(controller.count, 2);

      controller.countdown(0);
      expect(controller.count, 0);

      controller.think();
      expect(controller.pose, VidiPose.thinking);

      controller.didntCatch();
      expect(controller.pose, VidiPose.didntCatchThat);

      controller.encourage();
      expect(controller.pose, VidiPose.encouraging);

      controller.celebrate();
      expect(controller.pose, VidiPose.celebrating);

      controller.point();
      expect(controller.pose, VidiPose.pointing);

      controller.rest();
      expect(controller.pose, VidiPose.resting);

      controller.farewell();
      expect(controller.pose, VidiPose.wavingGoodbye);

      controller.read();
      expect(controller.pose, VidiPose.reading);

      controller.reportProblem();
      expect(controller.pose, VidiPose.somethingWentWrong);

      controller.perch();
      expect(controller.pose, VidiPose.perched);

      controller.setFacingRight(false);
      expect(controller.facingRight, isFalse);
    });
  });

  group('VidiView', () {
    testWidgets('renders placeholder wrapped in RepaintBoundary and updates pose', (tester) async {
      VidiAssetCache.reset();
      final controller = VidiController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VidiView(controller: controller, size: 120),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(VidiPlaceholder), findsOneWidget);
      expect(find.byType(RepaintBoundary), findsWidgets);
      expect(find.text('idle'), findsOneWidget);

      controller.talk();
      await tester.pump();
      expect(find.text('talking'), findsOneWidget);
    });

    testWidgets('falls back to static pose when MediaQuery.disableAnimations is true', (tester) async {
      VidiAssetCache.reset();
      final controller = VidiController(initialPose: VidiPose.celebrating);
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: VidiView(controller: controller, size: 120),
            ),
          ),
        ),
      );
      await tester.pump();

      final placeholder = tester.widget<VidiPlaceholder>(
        find.byType(VidiPlaceholder),
      );
      expect(placeholder.animate, isFalse);
      expect(placeholder.pose, VidiPose.celebrating);
      // No Transform.translate bob wrapper when animate is false.
      expect(
        find.descendant(
          of: find.byType(VidiPlaceholder),
          matching: find.byType(Transform),
        ),
        findsNothing,
      );
    });
  });
}
