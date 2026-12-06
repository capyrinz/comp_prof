/// Выбор изображения для игры категории Image.
///
/// Назначение: детерминированно выбрать один и тот же ассет для всех игроков
/// по идентификатору игры и сформировать seed для одинакового стартового
/// положения пазла. Список содержит иллюстрации, поставляемые в приложении.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class GameImageSelection {
  const GameImageSelection._({
    required this.gameId,
    required this.assetPath,
    required this.shuffleSeed,
  });

  static const List<String> assetPaths = <String>[
    'assets/images/onBoard1.png',
    'assets/images/onBoard2.png',
    'assets/images/onBoard3.png',
    'assets/images/card1.png',
    'assets/images/card2.png',
    'assets/images/card3.png',
    'assets/images/card4.png',
  ];

  final String gameId;
  final String assetPath;
  final int shuffleSeed;

  /// Возвращает стабильный выбор для переданного идентификатора игры.
  factory GameImageSelection.forGame(String gameId) {
    final int hash = _fnv1a(gameId.isEmpty ? 'combat' : gameId);
    return GameImageSelection._(
      gameId: gameId,
      assetPath: assetPaths[hash % assetPaths.length],
      shuffleSeed: hash,
    );
  }

  /// FNV-1a: простой детерминированный хэш без зависимости от версии Dart.
  static int _fnv1a(String value) {
    int hash = 0x811c9dc5;
    for (int i = 0; i < value.length; i++) {
      hash ^= value.codeUnitAt(i);
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash;
  }
}
