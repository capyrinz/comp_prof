import 'package:flutter_test/flutter_test.dart';
import 'package:prof2/domain/entities/game_image_selection.dart';

void main() {
  group('GameImageSelection', () {
    test('одинаковый gameId даёт одинаковый ассет и seed', () {
      final GameImageSelection first = GameImageSelection.forGame('combat-1');
      final GameImageSelection second = GameImageSelection.forGame('combat-1');

      expect(first.assetPath, second.assetPath);
      expect(first.shuffleSeed, second.shuffleSeed);
    });

    test('выбор входит в зарегистрированные Figma-ассеты', () {
      final GameImageSelection selection = GameImageSelection.forGame(
        'combat-2',
      );

      expect(GameImageSelection.assetPaths, contains(selection.assetPath));
      expect(selection.assetPath, startsWith('assets/images/'));
    });
  });
}
