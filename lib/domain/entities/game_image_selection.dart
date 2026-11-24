/// Выбор изображения для игры категории Image.
///
/// Назначение: детерминированно выбрать один и тот же ассет для всех игроков
/// по идентификатору игры и сформировать seed для одинакового стартового
/// положения пазла. Список ассетов — идентификаторы из Figma-макета.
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
    'assets/images/Group 65.png',
    'assets/images/Image(2).png',
    'assets/images/Image(3).png',
    'assets/images/Image(4).png',
    'assets/images/Group 66.png',
    'assets/images/Group 67.png',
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
