import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/tts_helper.dart';
import '../../../routes/app_routes.dart';
import '../../home/controllers/home_controller.dart';
import '../../new_chat/controllers/new_chat_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../models/chat_message_model.dart';
import '../widgets/out_of_credits_dialog.dart';

class AiChatConversationController extends GetxController {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  String userName = 'User';
  String? activeChatId;
  int? remainingCredits;
  bool isPremium = false;
  bool isSending = false;
  int? speakingIndex;
  Timer? _streamTimer;

  List<String> suggestions = ['How can I reduce my income tax?', 'Tax deduction?'];
  List<ChatMessageModel> messages = [];

  String get creditsLabel {
    if (isPremium) return 'Unlimited';
    if (remainingCredits == null) return 'No Limit';
    return '$remainingCredits Credits Left';
  }

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<SubscriptionController>()) {
      isPremium = Get.find<SubscriptionController>().isPremium;
    } else if (Get.isRegistered<HomeController>()) {
      isPremium = Get.find<HomeController>().planBanner.isPremium;
    }
    if (Get.isRegistered<HomeController>()) {
      userName = Get.find<HomeController>().userName;
    } else if (Get.isRegistered<ProfileController>()) {
      userName = Get.find<ProfileController>().user?.fullName ?? 'User';
    }
    loadCreditsAndSuggestions();
    final arg = Get.arguments;
    if (arg is Map && arg['chatId'] is String) {
      loadChat(arg['chatId'] as String);
    } else if (arg is String && arg.trim().isNotEmpty) {
      sendMessage(arg.trim());
    }
  }

  Future<void> loadCreditsAndSuggestions() async {
    final results = await Future.wait([
      ApiClient.get(ApiEndpoints.home),
      ApiClient.get(ApiEndpoints.chatSuggestions),
      ApiClient.get(ApiEndpoints.subscription),
    ]);
    final homeRes = results[0];
    if (homeRes.success && homeRes.data is Map<String, dynamic>) {
      final data = homeRes.data as Map<String, dynamic>;
      final usage = data['usage'] as Map<String, dynamic>?;
      final left = usage?['chatsLeft'] ?? data['chatsLeft'] ?? data['remainingCredits'];
      if (left is int) {
        remainingCredits = left;
      }
    }
    final subRes = results[2];
    if (subRes.success && subRes.data is Map<String, dynamic>) {
      final sub = subRes.data as Map<String, dynamic>;
      final status = sub['status']?.toString().toLowerCase() ?? '';
      final tier = (sub['tier'] ?? sub['planKey'] ?? '').toString().toLowerCase();
      final cancelled = status == 'cancelled' || status == 'canceled' || status == 'inactive';
      isPremium = !cancelled && (tier == 'premium' || tier == 'monthly' || tier == 'annual');
      final subLeft = sub['chatsLeft'] ?? sub['remainingCredits'];
      if (subLeft is int) {
        remainingCredits = subLeft;
      }
    }
    if (Get.isRegistered<NewChatController>() && remainingCredits != null) {
      final nc = Get.find<NewChatController>();
      nc.credits = remainingCredits!;
      nc.update();
    }
    final sugRes = results[1];
    if (sugRes.success && sugRes.data is List) {
      final list = (sugRes.data as List).map((e) => e is Map ? (e['text'] ?? e['title'] ?? '').toString() : e.toString()).where((s) => s.isNotEmpty).toList();
      if (list.isNotEmpty) suggestions = list;
    }
    update();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scrollController.hasClients) return;
      scrollController.animateTo(scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
    });
  }

  Future<void> loadChat(String chatId) async {
    activeChatId = chatId;
    isSending = true;
    update();
    final res = await ApiClient.get(ApiEndpoints.chatDetail(chatId));
    isSending = false;
    if (res.success && res.data is Map<String, dynamic>) {
      final rawMsgs = (res.data as Map<String, dynamic>)['messages'] as List<dynamic>? ?? [];
      messages = rawMsgs.whereType<Map<String, dynamic>>().map(ChatMessageModel.fromJson).toList();
    }
    update();
    scrollToBottom();
  }

  void selectSuggestion(String text) {
    messageController.text = text;
    update();
  }

  void startFreshChat() {
    _streamTimer?.cancel();
    stopSpeech();
    speakingIndex = null;
    activeChatId = null;
    messages.clear();
    messageController.clear();
    update();
  }

  void _syncCredits(int? serverChatsLeft) {
    if (serverChatsLeft != null) {
      remainingCredits = serverChatsLeft;
    } else if (!isPremium && (remainingCredits ?? 0) > 0) {
      remainingCredits = remainingCredits! - 1;
    }
    if (Get.isRegistered<NewChatController>() && remainingCredits != null) {
      final nc = Get.find<NewChatController>();
      nc.credits = remainingCredits!;
      nc.update();
    }
  }

  void _streamAssistantMessage(ChatMessageModel fullMsg) {
    _streamTimer?.cancel();
    final fullText = fullMsg.text;
    if (fullText.isEmpty) {
      messages.add(fullMsg);
      update();
      scrollToBottom();
      return;
    }
    final words = fullText.split(RegExp(r'(?<=\s)'));
    int idx = 0;
    final msgIndex = messages.length;
    messages.add(fullMsg.copyWith(text: ''));
    update();

    _streamTimer = Timer.periodic(const Duration(milliseconds: 35), (timer) {
      if (idx >= words.length) {
        timer.cancel();
        return;
      }
      final step = (idx + 2).clamp(0, words.length);
      final partial = words.sublist(0, step).join();
      idx = step;
      if (msgIndex < messages.length) {
        messages[msgIndex] = messages[msgIndex].copyWith(text: partial);
        update();
        scrollToBottom();
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> sendMessage([String? overrideText]) async {
    final text = (overrideText ?? messageController.text).trim();
    if (text.isEmpty || isSending) return;
    if (!isPremium && remainingCredits != null && remainingCredits! <= 0) { showOutOfCreditsDialog(); return; }

    messages.add(ChatMessageModel(text: text, isUser: true));
    messageController.clear();
    isSending = true;
    update();
    scrollToBottom();

    final res = activeChatId == null
        ? await ApiClient.post(ApiEndpoints.chats, body: {'message': text}, timeout: const Duration(seconds: 10))
        : await ApiClient.post(ApiEndpoints.chatMessages(activeChatId!), body: {'content': text}, timeout: const Duration(seconds: 10));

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
      final usage = data['usage'] as Map<String, dynamic>?;
      _syncCredits(usage?['chatsLeft'] as int?);

      final chat = data['chat'] as Map<String, dynamic>?;
      activeChatId ??= chat?['id']?.toString() ?? data['chatId']?.toString() ?? data['id']?.toString();

      ChatMessageModel? reply;
      final rawMsgs = data['messages'] as List<dynamic>?;
      if (rawMsgs != null && rawMsgs.isNotEmpty) {
        final parsed = rawMsgs.whereType<Map<String, dynamic>>().map(ChatMessageModel.fromJson).toList();
        if (parsed.isNotEmpty && !parsed.last.isUser) reply = parsed.last;
      } else {
        final assistant = data['assistantMessage'] ?? data['message'];
        if (assistant is Map<String, dynamic>) {
          reply = ChatMessageModel.fromJson(assistant);
        } else {
          final t = (data['reply'] ?? data['answer'] ?? data['content'] ?? data['text'])?.toString();
          if (t != null && t.trim().isNotEmpty) reply = ChatMessageModel(text: t.trim(), isUser: false);
        }
      }
      if (reply != null) { _streamAssistantMessage(reply); return; }
      if (activeChatId != null) await loadChat(activeChatId!);
    } else {
      final err = res.message.toLowerCase().contains('timeout')
          ? 'Request timed out. Please try again.'
          : (res.message.isNotEmpty ? res.message : 'Something went wrong. Please try again.');
      messages.add(ChatMessageModel(text: err, isUser: false, status: 'error'));
    }
    update();
    scrollToBottom();
  }

  void copyMessage(String text) {
    Clipboard.setData(ClipboardData(text: text));
    AppSnackbar.showInfo(title: 'Copied', message: 'Response copied to clipboard.');
  }

  Future<void> reactToMessage(int index, String value) async {
    if (index < 0 || index >= messages.length) return;
    final msg = messages[index];
    final next = msg.feedback == value ? null : value;
    messages[index] = next == null ? msg.copyWith(clearFeedback: true) : msg.copyWith(feedback: next);
    update();
    if (activeChatId != null && msg.id.isNotEmpty) {
      await ApiClient.post(ApiEndpoints.messageFeedback(activeChatId!, msg.id), body: {'value': next});
    }
  }

  void toggleSpeakMessage(int index, String text) {
    if (speakingIndex == index) {
      stopSpeech();
      speakingIndex = null;
      update();
      return;
    }
    speakingIndex = index;
    update();
    speakText(text, onEnd: () { if (speakingIndex == index) { speakingIndex = null; update(); } });
  }

  void showOutOfCreditsDialog() {
    Get.dialog(OutOfCreditsDialog(onUpgrade: () { Get.back(); Get.toNamed(AppRoutes.upgrade); }), barrierColor: Colors.black.withValues(alpha: 0.2));
  }

  void openHistory() => Get.toNamed(AppRoutes.chatHistory);

  @override
  void onClose() {
    _streamTimer?.cancel();
    stopSpeech();
    messageController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
