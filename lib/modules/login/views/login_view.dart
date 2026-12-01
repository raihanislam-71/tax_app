import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';
import '../../../core/utils/password_text_editing_controller.dart';
import '../../../core/widgets/app_background_scaffold.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/primary_button.dart';
import '../controllers/login_controller.dart';
import '../widgets/login_input_field.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = PasswordTextEditingController();
  late final LoginController _loginController;

  @override
  void initState() {
    super.initState();
    _loginController = Get.find<LoginController>();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitLogin() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      AppSnackbar.showError(
        title: 'Login',
        message: 'Please fix the errors in the form.',
      );
      return;
    }
    _loginController.submitLogin(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      backgroundAsset: AppAssets.loginBackground,
      body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: GetBuilder<LoginController>(
                      builder: (loginController) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 32),
                              const AppLogo(width: 132, assetPath: AppAssets.splashLogo),
                              const SizedBox(height: 32),
                              _welcomeHeading(),
                              const SizedBox(height: 24),
                              LoginInputField(
                                label: 'Email Address',
                                hint: 'Enter your email',
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) => AppValidators.validateEmail(v ?? ''),
                              ),
                              const SizedBox(height: 16),
                              LoginInputField(
                                label: 'Password',
                                hint: 'Enter your password',
                                controller: _passwordController,
                                obscureText: !loginController.isPasswordVisible,
                                onVisibilityPressed: loginController.togglePasswordVisibility,
                                validator: (v) => AppValidators.validatePassword(v ?? ''),
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: loginController.openForgotPassword,
                                  style: TextButton.styleFrom(
                                    minimumSize: Size.zero,
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    'Forgot password?',
                                    style: TextStyle(
                                      color: AppColors.blue,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              PrimaryButton(
                                label: 'Log In',
                                height: 56,
                                isLoading: loginController.isLoading,
                                onPressed: _submitLogin,
                              ),
                              const SizedBox(height: 16),
                              _registerPrompt(loginController),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      ),
    );
  }

  Widget _welcomeHeading() => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WELCOME BACK',
            style: TextStyle(color: AppColors.cyan, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8),
          ),
          SizedBox(height: 6),
          Text(
            'Log in to TaxRelief',
            style: TextStyle(color: AppColors.ink, fontSize: 24, fontWeight: FontWeight.w800),
          ),
        ],
      );

  Widget _registerPrompt(LoginController loginController) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("Don't have an account? ", style: TextStyle(color: AppColors.grey, fontSize: 14.5)),
          GestureDetector(
            onTap: loginController.openCreateAccount,
            child: const Text(
              'Register',
              style: TextStyle(color: AppColors.primary, fontSize: 14.5, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      );
}
