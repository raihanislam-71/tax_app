import 'package:get/get.dart';

import '../../../routes/app_routes.dart';

class AiChatController extends GetxController {
  bool isAgreed = false;

  void toggleAgreement() {
    isAgreed = !isAgreed;
    update();
  }

  void startChatting() {
    if (!isAgreed) return;
    Get.toNamed(AppRoutes.newChat);
  }
}
