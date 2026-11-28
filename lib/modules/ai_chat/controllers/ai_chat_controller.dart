import 'package:get/get.dart';

import '../../../core/utils/app_snackbar.dart';

class AiChatController extends GetxController {
  bool isAgreed = false;

  void toggleAgreement() {
    isAgreed = !isAgreed;
    update();
  }

  void startChatting() {
    if (!isAgreed) {
      AppSnackbar.showError(
        title: 'AI Disclaimer',
        message: 'Please agree to the AI Disclaimer to continue.',
      );
      return;
    }
    AppSnackbar.showSuccess(
      title: 'AI Tax Assistant',
      message: 'AI chat session started.',
    );
  }
}
