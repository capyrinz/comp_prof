import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:network_layer/network_layer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../domain/entities/image_limits.dart';
import '../di/dependency_scope.dart';
import '../widgets/app_avatar.dart';

/// Экран профиля игрока с безопасным выбором и сохранением аватара.
///
/// Назначение: ограничить размер фото перед декодированием, сохранить его
/// в локальный файл и восстановить путь из сессии после перезапуска.
/// Отказ в разрешении камеры/галереи обрабатывается без падения приложения.
///
/// Дата создания: 15-11-2026
/// Автор создания: 7
class PlayerInformationScreen extends StatefulWidget {
  const PlayerInformationScreen({super.key, this.isCurrentUser = false});

  final bool isCurrentUser;

  @override
  State<PlayerInformationScreen> createState() =>
      _PlayerInformationScreenState();
}

class _PlayerInformationScreenState extends State<PlayerInformationScreen> {
  final ImagePicker _picker = ImagePicker();

  File? _imageFile;
  bool _isProcessing = false;
  bool _avatarRestored = false;

  @override
  void initState() {
    super.initState();
    AppLogger.info('PlayerInformationScreen', 'Жизненный цикл', 'initState');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.isCurrentUser || _avatarRestored) return;
    _avatarRestored = true;
    unawaited(_restoreAvatar());
  }

  Future<void> _restoreAvatar() async {
    try {
      final String? path = await DependencyScope.of(context).sessionRepository
          .getAvatarPath();
      if (path == null || path.isEmpty) return;
      final File file = File(path);
      if (!await file.exists()) return;
      if (mounted) setState(() => _imageFile = file);
      AppLogger.debug(
        'PlayerInformationScreen',
        'Кэш аватара',
        'Аватар восстановлен: $path',
      );
    } catch (error) {
      AppLogger.error('PlayerInformationScreen', 'Кэш аватара', '$error');
    }
  }

  void _showImageSourceDialog() {
    AppLogger.debug(
      'PlayerInformationScreen',
      'Пользовательский ввод',
      'Открыто меню смены аватара',
    );
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: AppColors.primary,
                ),
                title: const Text('Выбрать из галереи'),
                onTap: () {
                  Navigator.pop(context);
                  unawaited(_pickAndSave(ImageSource.gallery));
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: AppColors.primary),
                title: const Text('Сделать фото'),
                onTap: () {
                  Navigator.pop(context);
                  unawaited(_pickAndSave(ImageSource.camera));
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickAndSave(ImageSource source) async {
    if (_isProcessing) return;
    final AppDependencies dependencies = DependencyScope.of(context);
    setState(() => _isProcessing = true);
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        maxWidth: ImageLimits.avatarMaxSize.toDouble(),
        maxHeight: ImageLimits.avatarMaxSize.toDouble(),
        imageQuality: ImageLimits.avatarJpegQuality,
      );
      if (picked == null) {
        AppLogger.debug(
          'PlayerInformationScreen',
          'Пользовательский ввод',
          'Выбор отменён',
        );
        return;
      }

      final File saved = await _saveBoundedAvatar(File(picked.path));
      await dependencies.sessionRepository.saveAvatarPath(saved.path);
      if (!mounted) return;
      setState(() => _imageFile = saved);
      unawaited(
        dependencies.analytics.reportEvent('avatar_updated', <String, Object>{
          'source': source.name,
        }),
      );
      AppLogger.info(
        'PlayerInformationScreen',
        'Фото',
        'Аватар сохранён: ${saved.path}',
      );
    } on PlatformException catch (error, stackTrace) {
      AppLogger.error(
        'PlayerInformationScreen',
        'Разрешения',
        '$error — $stackTrace',
      );
      if (mounted) _showMessage(_permissionMessage(error.code));
    } catch (error, stackTrace) {
      AppLogger.error(
        'PlayerInformationScreen',
        'Фото',
        '$error — $stackTrace',
      );
      if (mounted) _showMessage('Не удалось обработать фото');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  /// Принудительно ограничивает размер уже выбранного файла и копирует
  /// его в постоянную директорию приложения, а не во временный кэш picker-а.
  Future<File> _saveBoundedAvatar(File source) async {
    final Uint8List bytes = await source.readAsBytes();
    final img.Image? decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw const FormatException('Не удалось декодировать изображение');
    }

    final int longestSide = decoded.width > decoded.height
        ? decoded.width
        : decoded.height;
    final double scale = ImageLimits.avatarMaxSize / longestSide;
    final img.Image resized = scale < 1
        ? img.copyResize(
            decoded,
            width: (decoded.width * scale).round(),
            height: (decoded.height * scale).round(),
            interpolation: img.Interpolation.average,
          )
        : decoded;

    final Directory documents = await getApplicationDocumentsDirectory();
    final Directory directory = Directory(
      '${documents.path}${Platform.pathSeparator}avatars',
    );
    await directory.create(recursive: true);
    final File destination = File(
      '${directory.path}${Platform.pathSeparator}avatar.jpg',
    );
    await destination.writeAsBytes(
      Uint8List.fromList(
        img.encodeJpg(resized, quality: ImageLimits.avatarJpegQuality),
      ),
      flush: true,
    );
    return destination;
  }

  String _permissionMessage(String code) {
    if (code.contains('camera')) {
      return 'Разрешите доступ к камере в настройках приложения';
    }
    return 'Разрешите доступ к галерее в настройках приложения';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  @override
  void dispose() {
    AppLogger.info('PlayerInformationScreen', 'Жизненный цикл', 'dispose');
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
          'Player\nInformation',
          style: AppTextStyles.title3Semibold.copyWith(
            color: AppColors.primary,
            height: 1.1,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: <Widget>[
                  GestureDetector(
                    onTap: widget.isCurrentUser ? _showImageSourceDialog : null,
                    child: Stack(
                      children: <Widget>[
                        AppAvatar(
                          radius: 40,
                          imagePath: _imageFile?.path,
                          highlighted: !widget.isCurrentUser,
                        ),
                        if (widget.isCurrentUser)
                          const Positioned(
                            bottom: 0,
                            right: 0,
                            child: CircleAvatar(
                              radius: 14,
                              backgroundColor: AppColors.primary,
                              child: Icon(
                                Icons.camera_alt,
                                size: 14,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        if (_isProcessing)
                          const Positioned.fill(
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: AppColors.white,
                                  strokeWidth: 3,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.isCurrentUser ? 'Stone Stellar' : 'Scott Brown',
                    style: AppTextStyles.title3Semibold,
                  ),
                  const SizedBox(height: 4),
                  Text('LvL 03', style: AppTextStyles.caption2Regular),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      _buildStat('Earned', '\$500'),
                      _buildStat('Played', '\$500'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Icon(Icons.military_tech, color: Colors.amber),
                      const SizedBox(width: 8),
                      Text(
                        'Gold Player',
                        style: AppTextStyles.captionSemibold.copyWith(
                          color: Colors.amber,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: MediaQuery.viewPaddingOf(context).bottom + 120),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: <Widget>[
        Text(label, style: AppTextStyles.caption2Regular),
        Text(
          value,
          style: AppTextStyles.textMedium.copyWith(color: AppColors.primary),
        ),
      ],
    );
  }
}
