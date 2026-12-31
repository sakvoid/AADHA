import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_living/main.dart';

void main() {
  testWidgets('M0 room route loads the contract harness', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AadhaApp()));
    expect(find.text('Rooms & flatmates'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Private room in a 3 BHK'), findsOneWidget);
    expect(find.text('₹17,900'), findsOneWidget);
  });
}
