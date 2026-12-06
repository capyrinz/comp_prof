import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Экран просмотра Privacy Policy и User Agreement.
///
/// Назначение: показать текст нормативного документа из ассетов приложения.
///
/// Дата создания: 29-11-2026
/// Автор создания: 7
class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({super.key, required this.isPrivacyPolicy});

  final bool isPrivacyPolicy;

  @override
  Widget build(BuildContext context) {
    final String title = isPrivacyPolicy ? 'Privacy Policy' : 'User Agreement';
    final String asset = isPrivacyPolicy
        ? 'assets/docs/privacy_policy.txt'
        : 'assets/docs/user_agreement.txt';

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.primary),
        title: Text(
          title,
          style: AppTextStyles.title3Semibold.copyWith(
            color: AppColors.primary,
          ),
        ),
      ),
      body: FutureBuilder<String>(
        future: rootBundle.loadString(asset),
        builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Text(
              snapshot.data ?? '',
              style: AppTextStyles.captionRegular.copyWith(height: 1.5),
            ),
          );
        },
      ),
    );
  }
}
