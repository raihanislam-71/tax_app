import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/primary_button.dart';
import '../../routes/app_routes.dart';

class CreateAccountView extends StatelessWidget {
  const CreateAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(AppAssets.createAccountBg, fit: BoxFit.cover),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppLogo(width: 123),
                  const SizedBox(height: 22),
                  const Text(
                    'GET STARTED',
                    style: TextStyle(
                      color: AppColors.cyan,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Create your account',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const AppTextField(
                    label: 'Full Name',
                    hint: 'Enter Your Full Name',
                  ),
                  const SizedBox(height: 14),
                  const AppTextField(
                    label: 'Email Address',
                    hint: 'Enter Your Email',
                  ),
                  const SizedBox(height: 14),
                  const AppTextField(
                    label: 'Phone number',
                    hint: '82 555 1234',
                  ),
                  const SizedBox(height: 14),
                  const AppTextField(
                    label: 'Password',
                    hint: '*******',
                    obscureText: true,
                  ),
                  const SizedBox(height: 14),
                  const AppTextField(
                    label: 'Confirm Password',
                    hint: '*******',
                    obscureText: true,
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Create Account',
                    onPressed: () => Get.offAllNamed(AppRoutes.home),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('Already have an account? Log in'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
