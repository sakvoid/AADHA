import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_living/main.dart';

void main() {
  testWidgets('M0 room route loads the contract harness', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: ProviderScope(child: AadhaApp()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.text('Rooms & flatmates'), findsOneWidget);
    expect(find.text('Private room in a 3 BHK'), findsOneWidget);
    expect(find.text('₹17,900'), findsOneWidget);
  });
}
