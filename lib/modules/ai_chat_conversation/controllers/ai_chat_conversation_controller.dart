import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../models/chat_message_model.dart';
import '../widgets/out_of_credits_dialog.dart';

class AiChatConversationController extends GetxController {
  final TextEditingController messageController = TextEditingController();

  String userName = 'User';
  String? activeChatId;
  int remainingCredits = 250;
  bool isSending = false;
  List<String> suggestions = [
    'How can I reduce my income tax?',
    'Tax deduction?',
  ];
  List<ChatMessageModel> messages = [];

  @override
  void onInit() {
    super.onInit();
    _loadSuggestions();
    final arg = Get.arguments;
    if (arg is Map && arg['chatId'] is String) {
      loadChat(arg['chatId'] as String);
    } else if (arg is String && arg.trim().isNotEmpty) {
      sendMessage(arg.trim());
    }
  }

  Future<void> _loadSuggestions() async {
    final res = await ApiClient.get(ApiEndpoints.chatSuggestions);
    if (res.success && res.data is List) {
      final list = (res.data as List)
          .map((e) => e is Map ? (e['text'] ?? e['title'] ?? '').toString() : e.toString())
          .where((s) => s.isNotEmpty)
          .toList();
      if (list.isNotEmpty) {
        suggestions = list;
        update();
      }
    }
  }

  Future<void> loadChat(String chatId) async {
    activeChatId = chatId;
    isSending = true;
    update();

    final res = await ApiClient.get(ApiEndpoints.chatDetail(chatId));
    isSending = false;

    if (res.success && res.data is Map<String, dynamic>) {
      final data = res.data as Map<String, dynamic>;
      final rawMsgs = data['messages'] as List<dynamic>? ?? [];
      messages = rawMsgs
          .whereType<Map<String, dynamic>>()
          .map(ChatMessageModel.fromJson)
          .toList();
    }
    update();
  }

  void selectSuggestion(String text) {
    messageController.text = text;
    update();
  }

  void startFreshChat() {
    activeChatId = null;
    messages.clear();
    messageController.clear();
    update();
  }

  Future<void> sendMessage([String? overrideText]) async {
    final text = (overrideText ?? messageController.text).trim();
    if (text.isEmpty || isSending) return;

    messages.add(ChatMessageModel(text: text, isUser: true));
    messageController.clear();
    isSending = true;
    update();

    final ApiResponse res;
    if (activeChatId == null) {
      res = await ApiClient.post(
        ApiEndpoints.chats,
        body: {'message': text},
      );
    } else {
      res = await ApiClient.post(
        ApiEndpoints.chatMessages(activeChatId!),
        body: {'content': text},
      );
    }

    isSending = false;

    if (res.statusCode == 402 || res.code == 'CHAT_LIMIT_REACHED') {
      messages.removeLast();
      remainingCredits = 0;
      update();
      showOutOfCreditsDialog();
      return;
    }

    if (res.success && res.data is Map<String, dynamic>) {
      final data = res.data as Map<String, dynamic>;
      if (data['usage'] is Map<String, dynamic>) {
        final usage = data['usage'] as Map<String, dynamic>;
        remainingCredits = usage['chatsLeft'] as int? ?? remainingCredits;
      }

      if (activeChatId == null) {
        final chat = data['chat'] as Map<String, dynamic>?;
        activeChatId = chat?['id'] as String?;
        final rawMsgs = data['messages'] as List<dynamic>? ?? [];
        messages = rawMsgs
            .whereType<Map<String, dynamic>>()
            .map(ChatMessageModel.fromJson)
            .toList();
      } else {
        final assistant = data['assistantMessage'] as Map<String, dynamic>?;
        if (assistant != null) {
          messages.add(ChatMessageModel.fromJson(assistant));
        }
      }
    } else {
      AppSnackbar.showError(
        title: 'AI Chat',
        message: res.message.isNotEmpty ? res.message : 'Failed to get response.',
      );
    }
    update();
  }

  Future<void> retryMessage(String messageId) async {
    if (activeChatId == null || messageId.isEmpty) return;
    final res = await ApiClient.post(
      ApiEndpoints.retryMessage(activeChatId!, messageId),
    );
    if (res.success && activeChatId != null) {
      await loadChat(activeChatId!);
    }
  }

  Future<void> sendFeedback(String messageId, String? value) async {
    if (activeChatId == null || messageId.isEmpty) return;
    await ApiClient.post(
      ApiEndpoints.messageFeedback(activeChatId!, messageId),
      body: {'value': value},
    );
  }

  void showOutOfCreditsDialog() {
    Get.dialog(
      OutOfCreditsDialog(
        onUpgrade: () {
          Get.back();
          Get.toNamed(AppRoutes.upgrade);
        },
      ),
      barrierColor: Colors.black.withValues(alpha: 0.2),
    );
  }

  void openHistory() => Get.toNamed(AppRoutes.chatHistory);

  @override
  void onClose() {
    messageController.dispose();
    super.onClose();
  }
}
