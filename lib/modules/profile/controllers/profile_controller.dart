import 'dart:typed_data';
import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/models/network_models.dart';
import '../../../core/network/token_storage.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';
import '../../../core/utils/camera_capture.dart';
import '../../../core/utils/image_picker_helper.dart';
import '../../../routes/app_routes.dart';
import '../../home/controllers/home_controller.dart';
import '../widgets/logout_confirmation_dialog.dart';

class ProfileController extends GetxController {
  UserModel? user;
  Uint8List? pickedAvatarBytes;
  String? pickedAvatarName;
  String countryCode = '+1';
  bool saveChatHistory = true;
  bool usageAnalytics = false;
  bool marketingEmails = false;
  int unreadNotifications = 0;
  bool aiDisclaimerAccepted = false;
  bool isPremium = false;
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    isLoading = true;
    update();

    final res = await ApiClient.get(ApiEndpoints.me);
    isLoading = false;

    if (res.success && res.data is Map<String, dynamic>) {
      final data = res.data as Map<String, dynamic>;
      user = UserModel.fromJson(data);
      countryCode = user?.phoneCode ?? '+1';
      unreadNotifications = data['unreadNotifications'] as int? ?? 0;
      aiDisclaimerAccepted = data['aiDisclaimerAccepted'] as bool? ?? false;
      final tier = (data['tier'] ?? data['planKey'] ?? (data['subscription'] is Map ? (data['subscription'] as Map)['tier'] : null) ?? '')
          .toString()
          .toLowerCase();
      isPremium = tier == 'premium' || tier == 'monthly' || tier == 'annual';

      final privacy = data['privacy'] as Map<String, dynamic>?;
      if (privacy != null) {
        saveChatHistory = privacy['saveChatHistory'] as bool? ?? true;
        usageAnalytics = privacy['usageAnalytics'] as bool? ?? false;
        marketingEmails = privacy['marketingEmails'] as bool? ?? false;
      }
    }
    update();
  }

  void updateCountryCode(String value) {
    countryCode = value;
    update();
  }

  Future<void> pickAvatar({required bool fromCamera}) async {
    final picked = fromCamera
        ? await captureCameraPhoto()
        : await pickImage(fromCamera: false);
    if (picked == null) return;
    pickedAvatarBytes = picked.bytes;
    pickedAvatarName = picked.name;
    update();
  }

  Future<void> toggleSaveChatHistory(bool value) async {
    saveChatHistory = value;
    update();
    await _updatePrivacy();
  }

  Future<void> toggleUsageAnalytics(bool value) async {
    usageAnalytics = value;
    update();
    await _updatePrivacy();
  }

  Future<void> toggleMarketingEmails(bool value) async {
    marketingEmails = value;
    update();
    await _updatePrivacy();
  }

  Future<void> _updatePrivacy() async {
    final res = await ApiClient.patch(
      ApiEndpoints.mePrivacy,
      body: {
        'saveChatHistory': saveChatHistory,
        'usageAnalytics': usageAnalytics,
        'marketingEmails': marketingEmails,
      },
    );
    if (!res.success) {
      AppSnackbar.showError(
        title: 'Privacy',
        message: res.message.isNotEmpty ? res.message : 'Failed to update setting.',
      );
    }
  }

  Future<void> saveProfile({
    required String fullName,
    required String email,
    required String phoneNumber,
  }) async {
    final error = AppValidators.validateRequired(fullName, 'full name') ??
        AppValidators.validateEmail(email) ??
        AppValidators.validatePhone(phoneNumber);
    if (error != null) {
      AppSnackbar.showError(title: 'Edit Profile', message: error);
      return;
    }

    isLoading = true;
    update();

    final res = await ApiClient.multipart(
      'PATCH',
      ApiEndpoints.me,
      fields: {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'phoneCode': countryCode,
        'phone': phoneNumber.trim(),
      },
      fileField: pickedAvatarBytes != null ? 'avatar' : null,
      fileBytes: pickedAvatarBytes,
      fileName: pickedAvatarName,
    );

    isLoading = false;
    update();

    if (res.success) {
      await fetchProfile();
      if (Get.isRegistered<HomeController>() && user != null) {
        final home = Get.find<HomeController>();
        home.userName = user!.fullName;
        home.update();
      }
      AppSnackbar.showSuccess(
        title: 'Edit Profile',
        message: 'Profile changes saved.',
      );
      Get.back();
    } else {
      AppSnackbar.showError(
        title: 'Edit Profile',
        message: res.message.isNotEmpty ? res.message : 'Failed to update profile.',
      );
    }
  }

  Future<void> exportMyData() async {
    final res = await ApiClient.post(ApiEndpoints.exportData);
    if (res.success) {
      AppSnackbar.showSuccess(
        title: 'Download Data',
        message: res.message.isNotEmpty
            ? res.message
            : 'Data export requested. Check your email.',
      );
    } else {
      AppSnackbar.showError(
        title: 'Download Data',
        message: res.message.isNotEmpty ? res.message : 'Export failed.',
      );
    }
  }

  Future<void> deleteAllChats() async {
    final res = await ApiClient.delete(ApiEndpoints.deleteAllChats);
    if (res.success) {
      AppSnackbar.showDelete(title: 'Delete Chats', message: 'All chats deleted.');
    } else {
      AppSnackbar.showError(
        title: 'Delete Chats',
        message: res.message.isNotEmpty ? res.message : 'Failed to delete chats.',
      );
    }
  }

  Future<void> deleteAllDocuments() async {
    final res = await ApiClient.delete(ApiEndpoints.deleteAllDocuments);
    if (res.success) {
      AppSnackbar.showDelete(
        title: 'Delete Documents',
        message: 'All documents deleted.',
      );
    } else {
      AppSnackbar.showError(
        title: 'Delete Documents',
        message: res.message.isNotEmpty ? res.message : 'Failed to delete documents.',
      );
    }
  }

  void deleteAccount() => Get.toNamed(AppRoutes.deleteAccount);

  Future<void> confirmDeleteAccount(String confirmationText) async {
    if (confirmationText.trim() != 'DELETE') {
      AppSnackbar.showError(
        title: 'Delete Account',
        message: 'Please type DELETE to confirm.',
      );
      return;
    }

    final res = await ApiClient.delete(
      ApiEndpoints.me,
      body: {'confirm': 'DELETE', 'reason': 'User requested deletion'},
    );

    if (res.success) {
      await TokenStorage.clearTokens();
      Get.offAllNamed(AppRoutes.accountDeleted);
    } else {
      AppSnackbar.showError(
        title: 'Delete Account',
        message: res.message.isNotEmpty ? res.message : 'Failed to delete account.',
      );
    }
  }

  void confirmLogout() {
    Get.dialog(
      LogoutConfirmationDialog(
        onConfirm: () {
          Get.back();
          logout();
        },
      ),
    );
  }

  Future<void> logout() async {
    await ApiClient.post(ApiEndpoints.logout);
    await TokenStorage.clearTokens();
    Get.offAllNamed(AppRoutes.login);
  }
}
