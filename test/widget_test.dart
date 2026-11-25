import 'package:flutter_test/flutter_test.dart';
import 'package:prof2/main.dart';

import 'support/fake_dependencies.dart';

void main() {
  testWidgets(
    'Splash показывает заставку, затем онбординг при первом запуске',
    (WidgetTester tester) async {
      final FakeSessionRepository session = FakeSessionRepository();

      await tester.pumpWidget(
        MyApp(dependencies: buildFakeDependencies(session: session)),
      );

      expect(find.text('GAMETIME'), findsOneWidget);
      expect(session.onboardingCompleted, isFalse);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(find.textContaining('Get Paid!'), findsOneWidget);
    },
  );

  testWidgets(
    'Splash восстанавливает статистику для авторизованного пользователя',
    (WidgetTester tester) async {
      final FakeSessionRepository session = FakeSessionRepository()
        ..loggedIn = true
        ..lastScreen = '/statistics';

      await tester.pumpWidget(
        MyApp(dependencies: buildFakeDependencies(session: session)),
      );

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(find.text('Statistics'), findsWidgets);
    },
  );
}
