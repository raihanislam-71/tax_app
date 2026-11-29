import 'package:get/get.dart';

import '../../new_chat/controllers/new_chat_controller.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
    Get.lazyPut<NewChatController>(() => NewChatController(), fenix: true);
  }
}
