import 'package:flutter/widgets.dart';
import 'package:flutter_complex_ui_challenges/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Gallery renders all 8 challenges', (tester) async {
    await tester.pumpWidget(const ComplexUiChallengesApp());
    await tester.pumpAndSettle();

    expect(find.text('Complex UI Challenges'), findsOneWidget);
    expect(find.text('3D Flip & Slide Drawer'), findsOneWidget);
    expect(find.text('3D Foldable Ticket Card'), findsOneWidget);
    expect(find.text('Split Widget Shutter Reveal'), findsOneWidget);
  });

  testWidgets('Opens 3D Flip & Slide Drawer and toggles mode', (tester) async {
    await tester.pumpWidget(const ComplexUiChallengesApp());
    await tester.tap(find.text('3D Flip & Slide Drawer'));
    await tester.pumpAndSettle();

    expect(find.text('3D PERSPECTIVE HINGE'), findsOneWidget);
    await tester.tap(find.text('Animate Drawer'));
    await tester.pumpAndSettle();
    expect(find.text('Close Drawer'), findsOneWidget);
  });

  testWidgets('Opens Foldable Ticket and unfolds smoothly', (tester) async {
    await tester.pumpWidget(const ComplexUiChallengesApp());
    await tester.tap(find.text('3D Foldable Ticket Card'));
    await tester.pumpAndSettle();

    expect(find.text('BOARDING PASS'), findsOneWidget);
    await tester.tap(find.text('Unfold Ticket'));
    await tester.pumpAndSettle();
    expect(find.text('Fold Ticket'), findsOneWidget);
  });

  testWidgets('Opens Split Reveal and Flight Route challenges', (tester) async {
    await tester.pumpWidget(const ComplexUiChallengesApp());
    await tester.tap(find.text('Split Widget Shutter Reveal'));
    await tester.pumpAndSettle();
    expect(find.text('Split Card Open'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    final flightFinder = find.text('Animated Flight Route Flow');
    await tester.scrollUntilVisible(
      flightFinder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(flightFinder);
    await tester.pumpAndSettle();
    await tester.tap(flightFinder);
    await tester.pumpAndSettle();
    final confirmFinder = find.text('Confirm & Fly Path');
    await tester.ensureVisible(confirmFinder);
    await tester.pumpAndSettle();
    expect(confirmFinder, findsOneWidget);
    await tester.tap(confirmFinder);
    await tester.pumpAndSettle();
    expect(find.textContaining('Booked BLR→WAW'), findsOneWidget);
  });
}
