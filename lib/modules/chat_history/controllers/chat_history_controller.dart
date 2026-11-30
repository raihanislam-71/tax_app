import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../models/chat_history_item.dart';
import '../widgets/delete_chat_dialog.dart';

class ChatHistoryController extends GetxController {
  int selectedFilterIndex = 0;
  String searchQuery = '';
  bool isLoading = false;

  final List<String> filters = const [
    'All',
    'Today',
    'This Week',
    'This Month',
  ];

  static const _rangeValues = ['all', 'today', 'week', 'month'];

  List<ChatHistoryItem> items = [];

  @override
  void onInit() {
    super.onInit();
    fetchChats();
  }

  Future<void> fetchChats() async {
    isLoading = true;
    update();

    final res = await ApiClient.get(
      ApiEndpoints.chats,
      query: {
        'range': _rangeValues[selectedFilterIndex],
        'page': 1,
        'limit': 20,
        if (searchQuery.trim().isNotEmpty) 'search': searchQuery.trim(),
      },
    );

    isLoading = false;
    if (res.success && res.data is List) {
      items = (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(ChatHistoryItem.fromJson)
          .toList();
    }
    update();
  }

  List<ChatHistoryItem> get filteredItems {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return items;
    return items.where((item) {
      return item.title.toLowerCase().contains(query) ||
          item.subtitle.toLowerCase().contains(query);
    }).toList();
  }

  void selectFilter(int index) {
    if (selectedFilterIndex == index) return;
    selectedFilterIndex = index;
    fetchChats();
  }

  void updateSearch(String value) {
    searchQuery = value;
    update();
  }

  void openConversation(ChatHistoryItem item) {
    Get.toNamed(
      AppRoutes.aiChatConversation,
      arguments: {'chatId': item.id},
    );
  }

  void confirmDeleteItem(ChatHistoryItem item) {
    Get.dialog(
      DeleteChatDialog(
        title: 'Delete this chat?',
        message:
            '"${item.title}" will be removed from your history. This can\'t be undone.',
        onDelete: () async {
          Get.back();
          final res = await ApiClient.delete(ApiEndpoints.chatDetail(item.id));
          if (res.success) {
            items = items.where((e) => e.id != item.id).toList();
            update();
            AppSnackbar.showSuccess(
              title: 'Chat History',
              message: '"${item.title}" deleted.',
            );
          } else {
            AppSnackbar.showError(
              title: 'Chat History',
              message: res.message.isNotEmpty ? res.message : 'Delete failed.',
            );
          }
        },
      ),
      barrierColor: Colors.black.withValues(alpha: 0.42),
    );
  }

  void confirmDeleteOlderChats() {
    Get.dialog(
      DeleteChatDialog(
        title: 'Delete older chats?',
        message:
            'Older conversations (30+ days) will be removed. This can\'t be undone.',
        onDelete: () async {
          Get.back();
          final res = await ApiClient.post(
            ApiEndpoints.deleteOlderChats,
            body: {'olderThanDays': 30},
          );
          if (res.success) {
            await fetchChats();
            AppSnackbar.showSuccess(
              title: 'Chat History',
              message: 'Older chats deleted.',
            );
          }
        },
      ),
      barrierColor: Colors.black.withValues(alpha: 0.42),
    );
  }
}
