import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prof2/presentation/widgets/success_overlay.dart';

void main() {
  testWidgets('SuccessOverlay показывает контент и возвращает действие', (
    WidgetTester tester,
  ) async {
    late Future<SuccessOverlayResult?> overlay;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) {
            return Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    overlay = SuccessOverlay.show(
                      context,
                      SuccessOverlayType.winner,
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('You Winner'), findsOneWidget);
    expect(find.text('Discover combats'), findsOneWidget);
    final TextStyle style = DefaultTextStyle.of(
      tester.element(find.text('You Winner')),
    ).style;
    expect(style.decoration, isNot(TextDecoration.underline));

    await tester.tap(find.text('Discover combats'));
    await tester.pumpAndSettle();

    expect(await overlay, SuccessOverlayResult.primary);
  });
}
