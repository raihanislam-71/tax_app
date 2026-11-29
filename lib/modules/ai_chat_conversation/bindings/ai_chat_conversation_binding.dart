import 'package:get/get.dart';

import '../controllers/ai_chat_conversation_controller.dart';

class AiChatConversationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AiChatConversationController>(
      () => AiChatConversationController(),
    );
  }
}
