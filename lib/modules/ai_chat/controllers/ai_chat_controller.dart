import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';

class AiChatController extends GetxController {
  bool isAgreed = false;
  bool isLoading = false;

  void toggleAgreement() {
    isAgreed = !isAgreed;
    update();
  }

  Future<void> startChatting() async {
    if (!isAgreed) {
      AppSnackbar.showError(
        title: 'AI Disclaimer',
        message: 'Please agree to the AI Disclaimer to continue.',
      );
      return;
    }

    isLoading = true;
    update();
    await ApiClient.post(ApiEndpoints.acceptAiDisclaimer);
    isLoading = false;
    update();

    Get.toNamed(AppRoutes.aiChatConversation, arguments: Get.arguments);
  }
}
