import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:network_layer/network_layer.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../domain/entities/game_image_selection.dart';
import '../../domain/entities/image_limits.dart';
import '../di/dependency_scope.dart';
import '../navigation/app_routes.dart';
import '../widgets/game_timer.dart';
import '../widgets/puzzle_painter.dart';
import 'game_end_screen.dart';

/// Экран performance-сценария «Игра Image».
///
/// Назначение: собрать пазл 3x3 из детерминированно выбранного Figma-ассета,
/// ограничить декодируемую картинку по размеру, отправлять события AppMetrica
/// на каждое движение и на отправку результата, фиксировать сворачивание
/// приложения как поражение.
///
/// Дата создания: 15-11-2026
/// Автор создания: 7
class GameImageScreen extends StatefulWidget {
  const GameImageScreen({super.key, this.gameId = 'combat-image-1'});

  final String gameId;

  @override
  State<GameImageScreen> createState() => _GameImageScreenState();
}

class _GameImageScreenState extends State<GameImageScreen>
    with WidgetsBindingObserver {
  static const List<int> _solvedPieces = <int>[1, 2, 3, 4, 5, 6, 7, 8, 0];

  late final GameImageSelection _selection;
  late final ValueNotifier<int> _seconds;
  late final ImageStream _imageStream;
  late final ImageStreamListener _imageListener;

  List<int> _pieces = List<int>.from(_solvedPieces);
  ui.Image? _image;
  Timer? _timer;
  bool _isPlaying = false;
  bool _imageFailed = false;

  @override
  void initState() {
    super.initState();
    _selection = GameImageSelection.forGame(widget.gameId);
    _seconds = ValueNotifier<int>(0);
    _pieces = _shufflePieces();

    WidgetsBinding.instance.addObserver(this);
    _loadBoundedImage();
    _startTimer();

    AppLogger.info(
      'GameImageScreen',
      'Жизненный цикл',
      'initState, game=${_selection.gameId}, asset=${_selection.assetPath}',
    );
  }

  /// Декодирует ассет через ResizeImage: в памяти будет не исходный файл,
  /// а изображение со стороной не более [ImageLimits.puzzleCacheSize].
  void _loadBoundedImage() {
    final ImageProvider provider = ResizeImage(
      AssetImage(_selection.assetPath),
      width: ImageLimits.puzzleCacheSize,
      height: ImageLimits.puzzleCacheSize,
    );
    _imageStream = provider.resolve(
      ImageConfiguration(
        bundle: DefaultAssetBundle.of(context),
        devicePixelRatio: 1.0,
      ),
    );
    _imageListener = ImageStreamListener(
      (ImageInfo info, bool synchronousCall) {
        if (!mounted) return;
        setState(() => _image = info.image);
        AppLogger.debug(
          'GameImageScreen',
          'Кэш изображения',
          'Загружено ${info.image.width}x${info.image.height}',
        );
      },
      onError: (Object exception, StackTrace? stackTrace) {
        AppLogger.error(
          'GameImageScreen',
          'Кэш изображения',
          '$exception — $stackTrace',
        );
        if (mounted) setState(() => _imageFailed = true);
      },
    );
    _imageStream.addListener(_imageListener);
  }

  /// Перемешивает пазл валидными ходами с детерминированным seed.
  List<int> _shufflePieces() {
    final Random random = Random(_selection.shuffleSeed);
    final List<int> pieces = List<int>.from(_solvedPieces);
    for (int step = 0; step < 80; step++) {
      final int empty = pieces.indexOf(0);
      final List<int> validMoves = <int>[];
      if (empty - 3 >= 0) validMoves.add(empty - 3);
      if (empty + 3 < 9) validMoves.add(empty + 3);
      if (empty % 3 != 0) validMoves.add(empty - 1);
      if (empty % 3 != 2) validMoves.add(empty + 1);
      final int move = validMoves[random.nextInt(validMoves.length)];
      pieces[empty] = pieces[move];
      pieces[move] = 0;
    }
    if (_isSolved(pieces)) {
      final int move = pieces.indexOf(0) - 3 >= 0 ? pieces.indexOf(0) - 3 : 1;
      final int empty = pieces.indexOf(0);
      pieces[empty] = pieces[move];
      pieces[move] = 0;
    }
    return pieces;
  }

  void _startTimer() {
    _timer?.cancel();
    _seconds.value = 0;
    _isPlaying = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) _seconds.value++;
    });
  }

  bool _isSolved(List<int> pieces) {
    for (int i = 0; i < pieces.length; i++) {
      if (pieces[i] != _solvedPieces[i]) return false;
    }
    return true;
  }

  Future<void> _report(String event, Map<String, Object> attributes) async {
    await DependencyScope.of(context).analytics.reportEvent(event, attributes);
  }

  Future<void> _reportMove(int index) {
    return _report('image_puzzle_move', <String, Object>{
      'game_id': widget.gameId,
      'asset': _selection.assetPath,
      'tile': index,
      'seconds': _seconds.value,
    });
  }

  Future<void> _reportSubmit(String status) {
    return _report('image_puzzle_submit', <String, Object>{
      'game_id': widget.gameId,
      'asset': _selection.assetPath,
      'status': status,
      'duration_seconds': _seconds.value,
    });
  }

  Future<void> _onTileTap(int index) async {
    if (!_isPlaying) return;
    final int empty = _pieces.indexOf(0);
    final bool isAdjacent =
        (index == empty - 1 && index % 3 != 2) ||
        (index == empty + 1 && index % 3 != 0) ||
        index == empty - 3 ||
        index == empty + 3;
    if (!isAdjacent) return;

    unawaited(_reportMove(index));
    setState(() {
      _pieces[empty] = _pieces[index];
      _pieces[index] = 0;
    });

    if (_isSolved(_pieces)) {
      unawaited(_finish('win'));
    }
  }

  Future<void> _finish(String status) async {
    _timer?.cancel();
    _isPlaying = false;
    AppLogger.info(
      'GameImageScreen',
      'Результат',
      '$status за ${_seconds.value} сек',
    );
    await _reportSubmit(status);
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      AppRoutes.route(AppRoutes.gameEnd, const GameEndScreen()),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.paused || !_isPlaying) return;
    AppLogger.error(
      'GameImageScreen',
      'Проигрыш',
      'Игрок свернул приложение во время боя',
    );
    _timer?.cancel();
    _isPlaying = false;
    unawaited(_reportSubmit('paused'));
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Вы проиграли!'),
        content: const Text('Нельзя сворачивать приложение во время боя.'),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _imageStream.removeListener(_imageListener);
    _seconds.dispose();
    AppLogger.info('GameImageScreen', 'Жизненный цикл', 'dispose');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.primary),
        title: Text(
          'Game Image',
          style: AppTextStyles.title3Semibold.copyWith(
            color: AppColors.primary,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: <Widget>[
            GameTimer(seconds: _seconds),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('Category: Image', style: AppTextStyles.captionRegular),
                Text(
                  'Hint: Puzzle',
                  style: AppTextStyles.captionRegular.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: _buildBoard(),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Surrender',
              onPressed: () async {
                AppLogger.info(
                  'GameImageScreen',
                  'Пользовательский ввод',
                  'Игрок сдался',
                );
                await _finish('surrender');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoard() {
    final ui.Image? image = _image;
    if (image == null) {
      return Center(
        child: _imageFailed
            ? Icon(
                Icons.image_not_supported,
                size: 64,
                color: AppColors.primary,
              )
            : const CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double tile = constraints.maxWidth / 3;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (TapDownDetails details) {
            final int column = (details.localPosition.dx / tile).floor().clamp(
              0,
              2,
            );
            final int row = (details.localPosition.dy / tile).floor().clamp(
              0,
              2,
            );
            unawaited(_onTileTap(row * 3 + column));
          },
          child: CustomPaint(
            painter: PuzzlePainter(image: image, pieces: _pieces),
            size: Size(constraints.maxWidth, constraints.maxHeight),
          ),
        );
      },
    );
  }
}
