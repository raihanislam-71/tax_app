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
import '../controllers/create_account_controller.dart';
import '../widgets/country_phone_field.dart';
import '../widgets/create_account_input_field.dart';

class CreateAccountView extends StatefulWidget {
  const CreateAccountView({super.key});

  @override
  State<CreateAccountView> createState() => _CreateAccountViewState();
}

class _CreateAccountViewState extends State<CreateAccountView> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = PasswordTextEditingController();
  final _confirmPasswordController = PasswordTextEditingController();
  late final CreateAccountController _accountController;

  @override
  void initState() {
    super.initState();
    _accountController = Get.find<CreateAccountController>();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submitCreateAccount() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      AppSnackbar.showError(
        title: 'Create account',
        message: 'Please fix the errors in the form.',
      );
      return;
    }
    _accountController.createAccount(
      fullName: _fullNameController.text,
      email: _emailController.text,
      phoneNumber: _phoneController.text,
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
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
                    child: GetBuilder<CreateAccountController>(
                      builder: (accountController) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 18),
                              const AppLogo(width: 124, assetPath: AppAssets.splashLogo),
                              SizedBox(height: constraints.maxHeight * 0.05),
                              _welcomeHeading(),
                              const SizedBox(height: 20),
                              CreateAccountInputField(
                                label: 'Full Name',
                                hint: 'Enter your full name',
                                controller: _fullNameController,
                                validator: (v) => AppValidators.validateRequired(v ?? '', 'full name'),
                              ),
                              const SizedBox(height: 12),
                              CreateAccountInputField(
                                label: 'Email Address',
                                hint: 'Enter your email',
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) => AppValidators.validateEmail(v ?? ''),
                              ),
                              const SizedBox(height: 12),
                              const Text('Phone number', style: TextStyle(color: AppColors.grey, fontSize: 12.5, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 6),
                              CountryPhoneField(
                                countryCode: accountController.countryCode,
                                phoneController: _phoneController,
                                onCountryChanged: accountController.updateCountryCode,
                                validator: (v) => AppValidators.validatePhone(v ?? ''),
                              ),
                              const SizedBox(height: 12),
                              CreateAccountInputField(
                                label: 'Password',
                                hint: 'Enter your password',
                                controller: _passwordController,
                                obscureText: !accountController.isPasswordVisible,
                                onVisibilityPressed: accountController.togglePasswordVisibility,
                                validator: (v) => AppValidators.validatePassword(v ?? ''),
                              ),
                              const SizedBox(height: 12),
                              CreateAccountInputField(
                                label: 'Confirm Password',
                                hint: 'Confirm your password',
                                controller: _confirmPasswordController,
                                obscureText: !accountController.isConfirmPasswordVisible,
                                onVisibilityPressed: accountController.toggleConfirmPasswordVisibility,
                                validator: (v) => AppValidators.validateConfirmPassword(v ?? '', _passwordController.text),
                              ),
                              const SizedBox(height: 20),
                              PrimaryButton(
                                label: 'Create Account',
                                height: 56,
                                isLoading: accountController.isLoading,
                                onPressed: _submitCreateAccount,
                              ),
                              const SizedBox(height: 16),
                              _loginPrompt(accountController),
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
            'GET STARTED',
            style: TextStyle(color: AppColors.cyan, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8),
          ),
          SizedBox(height: 6),
          Text(
            'Create your account',
            style: TextStyle(color: AppColors.ink, fontSize: 24, fontWeight: FontWeight.w800),
          ),
        ],
      );

  Widget _loginPrompt(CreateAccountController accountController) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Already have an account? ', style: TextStyle(color: AppColors.grey, fontSize: 14.5)),
          GestureDetector(
            onTap: accountController.openLogin,
            child: const Text(
              'Log in',
              style: TextStyle(color: AppColors.cyan, fontSize: 14.5, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      );
}
