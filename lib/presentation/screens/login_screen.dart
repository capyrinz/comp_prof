import 'dart:async';

import 'package:flutter/material.dart';
import 'package:network_layer/network_layer.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../domain/validators/email_validator.dart';
import '../di/dependency_scope.dart';
import '../navigation/app_routes.dart';
import '../widgets/app_image.dart';
import 'legal_document_screen.dart';
import 'main_shell.dart';
import 'registration_screen.dart';

/// Экран авторизации с валидацией email и запросом через репозиторий.
///
/// Дата создания: 15-11-2026
/// Автор создания: 7
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _isPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    AppLogger.info('LoginScreen', 'Жизненный цикл', 'initState');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    AppLogger.info('LoginScreen', 'Жизненный цикл', 'dispose');
    super.dispose();
  }

  Future<void> _handleLogin() async {
    AppLogger.info(
      'LoginScreen',
      'Пользовательский ввод',
      'Нажата кнопка "Let\'s Combat!"',
    );
    if (!_formKey.currentState!.validate()) {
      AppLogger.error('LoginScreen', 'Валидация', 'Ошибки в полях формы');
      return;
    }

    setState(() => _isLoading = true);
    final AppDependencies dependencies = DependencyScope.of(context);
    try {
      await dependencies.authRepository.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      await dependencies.sessionRepository.saveLoginStatus(true);
      unawaited(dependencies.analytics.reportEvent('login_success'));
      if (!mounted) return;
      await Navigator.of(
        context,
      ).pushReplacement(AppRoutes.route(AppRoutes.landing, const MainShell()));
    } on AuthFailure catch (error) {
      AppLogger.error('LoginScreen', 'Авторизация', error.message);
      if (mounted) _showMessage(error.message);
    } catch (error) {
      AppLogger.error('LoginScreen', 'Авторизация', '$error');
      if (mounted) _showMessage('Не удалось войти');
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: AppImage(
                    'assets/images/login.png',
                    height: 170,
                    fit: BoxFit.contain,
                    cacheWidth: 640,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Welcome Back!',
                  style: AppTextStyles.title2Semibold.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Hi, kindly login to continue battle',
                  style: AppTextStyles.captionRegular.copyWith(
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 32),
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
                  validator: (String? value) => (value == null || value.isEmpty)
                      ? 'Введите пароль'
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
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () =>
                        _showMessage('Восстановление пароля скоро'),
                    child: Text(
                      'Forgot Password?',
                      style: AppTextStyles.captionSemibold.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : AppButton(text: "Let's Combat!", onPressed: _handleLogin),
                const SizedBox(height: 32),
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Connect With:',
                        style: AppTextStyles.captionSemibold.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.error,
                            radius: 20,
                            child: const Icon(
                              Icons.g_mobiledata,
                              color: AppColors.white,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 16),
                          CircleAvatar(
                            backgroundColor: AppColors.accent,
                            radius: 20,
                            child: const Icon(
                              Icons.facebook,
                              color: AppColors.white,
                              size: 30,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        AppRoutes.route(
                          'privacy_policy',
                          const LegalDocumentScreen(isPrivacyPolicy: true),
                        ),
                      ),
                      child: const Text('Privacy Policy'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        AppRoutes.route(
                          'user_agreement',
                          const LegalDocumentScreen(isPrivacyPolicy: false),
                        ),
                      ),
                      child: const Text('User Agreement'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: AppTextStyles.captionRegular,
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                          context,
                          AppRoutes.route(
                            AppRoutes.registration,
                            const RegistrationScreen(),
                          ),
                        ),
                        child: Text(
                          'Create Account',
                          style: AppTextStyles.captionSemibold.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
