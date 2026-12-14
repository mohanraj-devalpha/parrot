import 'package:flutter_test/flutter_test.dart';
import 'package:special_vidhya_vidi/main.dart';
import 'package:special_vidhya_vidi/vidi/vidi.dart';

void main() {
  testWidgets('SpecialVidhyaVidiApp renders hub and pose showcase tabs', (tester) async {
    VidiAssetCache.reset();
    await tester.pumpWidget(const SpecialVidhyaVidiApp());
    await tester.pump();

    expect(find.text('Vidi Animation Harness'), findsOneWidget);
    expect(find.text('Journey Map'), findsOneWidget);

    await tester.tap(find.text('Poses & Screens'));
    await tester.pump();

    expect(find.text('Screening Moments (Event API)'), findsOneWidget);
  });
}
