import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:special_vidhya_vidi/screens/restricted_screens.dart';
import 'package:special_vidhya_vidi/vidi/vidi.dart';

void main() {
  group('Restricted screens contain no VidiView', () {
    testWidgets('WordMatrixScreen has no VidiView or VidiPlaceholder', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: WordMatrixScreen()));
      expect(find.byType(VidiView), findsNothing);
      expect(find.byType(VidiPlaceholder), findsNothing);
    });

    testWidgets('StoryReadingScreen has no VidiView or VidiPlaceholder', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: StoryReadingScreen()));
      expect(find.byType(VidiView), findsNothing);
      expect(find.byType(VidiPlaceholder), findsNothing);
    });

    testWidgets('RapidNamingScreen has no VidiView or VidiPlaceholder', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: RapidNamingScreen()));
      expect(find.byType(VidiView), findsNothing);
      expect(find.byType(VidiPlaceholder), findsNothing);
    });
  });
}
