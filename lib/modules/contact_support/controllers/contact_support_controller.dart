import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';

class ContactSupportController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final messageController = TextEditingController();

  List<String> topics = [
    'billing',
    'fax',
    'account',
    'other',
  ];

  String selectedTopic = 'billing';
  bool isLoading = false;
  int get messageLength => messageController.text.length;

  @override
  void onInit() {
    super.onInit();
    _loadTopics();
  }

  Future<void> _loadTopics() async {
    final res = await ApiClient.get(ApiEndpoints.supportTopics);
    if (res.success && res.data is List) {
      final list = (res.data as List)
          .map((e) => e is Map ? (e['key'] ?? e['name'] ?? '').toString() : e.toString())
          .where((s) => s.isNotEmpty)
          .toList();
      if (list.isNotEmpty) {
        topics = list;
        selectedTopic = topics.first;
        update();
      }
    }
  }

  void selectTopic(String? topic) {
    if (topic == null) return;
    selectedTopic = topic;
    update();
  }

  void updateMessage(String _) => update();

  void showAttachmentNotice() {
    AppSnackbar.showError(
      title: 'Attachment unavailable',
      message: 'You can send your message without a screenshot.',
    );
  }

  Future<void> submitMessage() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading = true;
    update();

    final email = emailController.text.trim();
    final res = await ApiClient.multipart(
      'POST',
      ApiEndpoints.supportTickets,
      fields: {
        'topic': selectedTopic,
        'email': email,
        'message': messageController.text.trim(),
      },
    );

    isLoading = false;
    update();

    if (res.success) {
      final data = res.data as Map<String, dynamic>?;
      final ticketNum = data?['number']?.toString() ?? 'Submitted';
      Get.toNamed(
        AppRoutes.supportRequestSent,
        arguments: {'email': email, 'ticket': ticketNum},
      );
    } else {
      AppSnackbar.showError(
        title: 'Support',
        message: res.message.isNotEmpty ? res.message : 'Failed to submit ticket.',
      );
    }
  }

  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email address.';
    if (!GetUtils.isEmail(email)) return 'Enter a valid email address.';
    return null;
  }

  String? validateMessage(String? value) {
    if (value == null || value.trim().isEmpty) return 'Write a message first.';
    return null;
  }

  @override
  void onClose() {
    emailController.dispose();
    messageController.dispose();
    super.onClose();
  }
}
