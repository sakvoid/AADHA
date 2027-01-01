import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_living/contracts/tuesday_test.dart';
import 'package:shared_living/main.dart';
import 'package:shared_living/presentation/theme/aadha_theme.dart';
import 'package:shared_living/presentation/tuesday/tuesday_test_screen.dart';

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
    expect(find.text('AADHA'), findsOneWidget);
    await tester.tap(find.text('Begin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore fictional demo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I need a room'));
    await tester.pumpAndSettle();
    expect(find.text('FICTIONAL DEMO'), findsOneWidget);
    await tester.tap(find.text('A quiet room with morning light'));
    await tester.pumpAndSettle();
    expect(find.text('Request a viewing'), findsOneWidget);
  });

  testWidgets('M1 room and Tuesday Test remain reachable', (tester) async {
    await tester.pumpWidget(const MediaQuery(data: MediaQueryData(disableAnimations: true), child: ProviderScope(child: AadhaApp())));
    Navigator.of(tester.element(find.text('AADHA').first)).pushNamed('/room');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Private room in a 3 BHK'), findsOneWidget);
    expect(find.text('₹17,900'), findsOneWidget);
    await tester.tap(find.text('Try the Tuesday Test'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.text('The Tuesday Test'), findsOneWidget);
    expect(find.text('Late-night dishes'), findsOneWidget);
  });

  testWidgets('Tuesday screen fits narrow dark reduced-motion layout', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const questions = [
      TuesdayQuestion(
        topicKey: 'dishes',
        prompt: 'The sink is full before an early call.',
        choices: ['wash_now', 'before_breakfast', 'take_turns'],
        weight: 10,
      ),
    ];
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: AadhaTheme.dark(),
          home: const TuesdayTestScreen(
            state: TuesdayUiState(
              page: TuesdayPage.answering,
              status: TuesdayStatus.ready,
              questions: questions,
            ),
            onAction: _ignoreTuesdayAction,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('The Tuesday Test'), findsOneWidget);
    expect(find.text('The sink is full before an early call.'), findsOneWidget);
  });
}

void _ignoreTuesdayAction(TuesdayActionEvent _) {}
