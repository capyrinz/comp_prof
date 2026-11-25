import 'dart:async';

import 'package:flutter/material.dart';
import 'package:network_layer/network_layer.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../domain/validators/email_validator.dart';
import '../di/dependency_scope.dart';
import '../navigation/app_routes.dart';
import 'landing_screen.dart';
import 'login_screen.dart';

/// Экран создания аккаунта с валидацией email и вызовом репозитория.
///
/// Назначение: собрать данные пользователя, проверить их и сохранить
/// состояние авторизации после успешной регистрации.
///
/// Дата создания: 15-11-2026
/// Автор создания: 7
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    AppLogger.info('RegistrationScreen', 'Жизненный цикл', 'initState');
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _userNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    AppLogger.info('RegistrationScreen', 'Жизненный цикл', 'dispose');
    super.dispose();
  }

  Future<void> _handleRegistration() async {
    AppLogger.info(
      'RegistrationScreen',
      'Пользовательский ввод',
      'Нажата кнопка "Create Account"',
    );
    if (!_formKey.currentState!.validate()) {
      AppLogger.error(
        'RegistrationScreen',
        'Валидация',
        'Ошибки в полях формы',
      );
      return;
    }

    setState(() => _isLoading = true);
    final AppDependencies dependencies = DependencyScope.of(context);
    try {
      await dependencies.authRepository.register(
        fullName: _fullNameController.text.trim(),
        userName: _userNameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      await dependencies.sessionRepository.saveLoginStatus(true);
      unawaited(
        dependencies.analytics.reportEvent(
          'registration_success',
          <String, Object>{'email': _emailController.text.trim()},
        ),
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        AppRoutes.route(AppRoutes.landing, const LandingScreen()),
      );
    } on AuthFailure catch (error) {
      AppLogger.error('RegistrationScreen', 'Регистрация', error.message);
      if (mounted) _showMessage(error.message);
    } catch (error) {
      AppLogger.error('RegistrationScreen', 'Регистрация', '$error');
      if (mounted) _showMessage('Не удалось создать аккаунт');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
              child: Text(
                'Create Account',
                style: AppTextStyles.title2Semibold.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          height: 120,
                          width: 120,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person_add_alt_1,
                            size: 60,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Create Account',
                        style: AppTextStyles.title3Semibold,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Hi, kindly fill in the form to proceed combat',
                        style: AppTextStyles.captionRegular.copyWith(
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppInput(
                        hintText: 'Full Name',
                        controller: _fullNameController,
                        validator: (String? value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'Введите имя'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      AppInput(
                        hintText: 'User Name',
                        controller: _userNameController,
                        validator: (String? value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'Введите nickname'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      AppInput(
                        hintText: '+234  Your Phone',
                        controller: _phoneController,
                        validator: (String? value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'Введите телефон'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      AppInput(
                        hintText: 'Email',
                        controller: _emailController,
                        validator: EmailValidator.validate,
                      ),
                      const SizedBox(height: 16),
                      AppInput(
                        hintText: 'Password',
                        controller: _passwordController,
                        obscureText: !_isPasswordVisible,
                        validator: (String? value) =>
                            (value == null || value.length < 6)
                            ? 'Минимум 6 символов'
                            : null,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: AppColors.inputIcon,
                          ),
                          onPressed: () => setState(
                            () => _isPasswordVisible = !_isPasswordVisible,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppInput(
                        hintText: 'Confirm Password',
                        controller: _confirmPasswordController,
                        obscureText: !_isConfirmPasswordVisible,
                        validator: (String? value) =>
                            value != _passwordController.text
                            ? 'Пароли не совпадают'
                            : null,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isConfirmPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: AppColors.inputIcon,
                          ),
                          onPressed: () => setState(
                            () => _isConfirmPasswordVisible =
                                !_isConfirmPasswordVisible,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      _isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            )
                          : AppButton(
                              text: 'Create Account',
                              onPressed: _handleRegistration,
                            ),
                      const SizedBox(height: 24),
                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account? ',
                              style: AppTextStyles.captionRegular,
                            ),
                            GestureDetector(
                              onTap: () => Navigator.of(context).push(
                                AppRoutes.route(
                                  AppRoutes.login,
                                  const LoginScreen(),
                                ),
                              ),
                              child: Text(
                                'Login',
                                style: AppTextStyles.captionSemibold.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
