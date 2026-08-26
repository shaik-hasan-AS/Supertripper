import 'package:flutter_test/flutter_test.dart';
import 'package:supertripper/main.dart';

void main() {
  testWidgets('shows the software navigation controls', (tester) async {
    await tester.pumpWidget(const TripperApp());

    expect(find.text('Tripper Nav'), findsOneWidget);
    expect(find.text('Starting point'), findsOneWidget);
    expect(find.text('Load offline demo route'), findsOneWidget);
    expect(find.text('Companion Display'), findsOneWidget);
  });

  testWidgets('loads the offline route without an API request', (tester) async {
    await tester.pumpWidget(const TripperApp());

    await tester.tap(find.text('Load offline demo route'));
    await tester.pump();

    expect(find.text('420 m'), findsOneWidget);
    expect(find.text('Continue on Main Road'), findsOneWidget);
    expect(find.text('Current Step: 1/4'), findsOneWidget);
  });
}
