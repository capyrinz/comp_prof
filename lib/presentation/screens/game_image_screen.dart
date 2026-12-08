import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:network_layer/network_layer.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../domain/entities/game_image_selection.dart';
import '../navigation/app_routes.dart';
import '../widgets/game_timer.dart';
import '../widgets/success_overlay.dart';
import 'main_shell.dart';

/// Экран performance-сценария «Игра Image».
///
/// Назначение: показать пазл 3x3 из пронумерованных плиток, зафиксировать
/// результат и обработать сворачивание приложения как поражение.
///
/// Дата создания: 29-11-2026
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

  List<int> _pieces = List<int>.from(_solvedPieces);
  Timer? _timer;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _selection = GameImageSelection.forGame(widget.gameId);
    _seconds = ValueNotifier<int>(0);
    _pieces = _shufflePieces();
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
    AppLogger.info(
      'GameImageScreen',
      'Жизненный цикл',
      'initState, game=${_selection.gameId}',
    );
  }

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
      final int empty = pieces.indexOf(0);
      final int move = empty - 3 >= 0 ? empty - 3 : 1;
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

  void _onTileTap(int index) {
    if (!_isPlaying) return;
    final int empty = _pieces.indexOf(0);
    final bool isAdjacent =
        (index == empty - 1 && index % 3 != 2) ||
        (index == empty + 1 && index % 3 != 0) ||
        index == empty - 3 ||
        index == empty + 3;
    if (!isAdjacent) return;

    setState(() {
      _pieces[empty] = _pieces[index];
      _pieces[index] = 0;
    });
    if (_isSolved(_pieces)) _finish('win');
  }

  Future<void> _finish(String status) async {
    _timer?.cancel();
    _isPlaying = false;
    AppLogger.info(
      'GameImageScreen',
      'Результат',
      '$status за ${_seconds.value} сек',
    );
    if (!mounted) return;

    final SuccessOverlayResult? result = await SuccessOverlay.show(
      context,
      status == 'win' ? SuccessOverlayType.winner : SuccessOverlayType.lose,
    );
    if (!mounted) return;

    final bool openDiscover = result == SuccessOverlayResult.primary;
    Navigator.of(context).pushAndRemoveUntil(
      AppRoutes.route(
        openDiscover ? AppRoutes.discoverCombats : AppRoutes.landing,
        MainShell(initialIndex: openDiscover ? 1 : 2),
      ),
      (Route<dynamic> route) => false,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.paused || !_isPlaying) return;
    AppLogger.error(
      'GameImageScreen',
      'Проигрыш',
      'Приложение свернуто во время боя',
    );
    _timer?.cancel();
    _isPlaying = false;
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
              unawaited(_finish('lose'));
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
                      child: GridView.count(
                        crossAxisCount: 3,
                        physics: const NeverScrollableScrollPhysics(),
                        children: List<int>.generate(
                          9,
                          (int index) => index,
                        ).map(_buildTile).toList(growable: false),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            AppButton(text: 'Surrender', onPressed: () => _finish('surrender')),
          ],
        ),
      ),
    );
  }

  Widget _buildTile(int index) {
    final int piece = _pieces[index];
    return GestureDetector(
      onTap: () => _onTileTap(index),
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: piece == 0 ? AppColors.white : AppColors.primary,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary, width: 2),
        ),
        child: Center(
          child: Text(
            piece == 0 ? '' : '$piece',
            style: AppTextStyles.title2Semibold.copyWith(
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }
}
