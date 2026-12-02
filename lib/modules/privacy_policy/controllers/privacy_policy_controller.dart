import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/privacy_policy_model.dart';

class PrivacyPolicyController extends GetxController {
  bool isLoading = true;
  PrivacyPolicyModel section = const PrivacyPolicyModel(
    title: 'Privacy Policy',
    content: '',
  );

  @override
  void onInit() {
    super.onInit();
    fetchPrivacy();
  }

  Future<void> fetchPrivacy() async {
    isLoading = true;
    update();

    final res = await ApiClient.get(ApiEndpoints.contentPrivacy, withAuth: false);
    isLoading = false;

    final parsed = _extractContent(res.data, fallbackTitle: 'Privacy Policy');
    if (res.success && parsed.content.isNotEmpty) {
      section = parsed;
    } else if (section.content.isEmpty) {
      section = const PrivacyPolicyModel(
        title: 'Privacy Policy',
        content: 'Unable to load Privacy Policy right now. Pull down to retry.',
      );
    }
    update();
  }

  PrivacyPolicyModel _extractContent(dynamic raw, {required String fallbackTitle}) {
    String title = fallbackTitle;
    String body = '';
    if (raw is String) {
      body = raw;
    } else if (raw is Map<String, dynamic>) {
      title = raw['title']?.toString().trim().isNotEmpty == true
          ? raw['title'].toString().trim()
          : fallbackTitle;
      body = (raw['content'] ?? raw['body'] ?? raw['text'] ?? raw['description'] ?? '')
          .toString();
      if (body.trim().isEmpty && raw['sections'] is List) {
        body = (raw['sections'] as List)
            .whereType<Map<String, dynamic>>()
            .map((s) => '${s['title'] ?? ''}\n${s['content'] ?? s['body'] ?? ''}'.trim())
            .where((s) => s.isNotEmpty)
            .join('\n\n');
      }
    } else if (raw is List) {
      body = raw
          .whereType<Map<String, dynamic>>()
          .map((s) => '${s['title'] ?? ''}\n${s['content'] ?? s['body'] ?? ''}'.trim())
          .where((s) => s.isNotEmpty)
          .join('\n\n');
    }
    final cleaned = body
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .trim();
    return PrivacyPolicyModel(title: title, content: cleaned);
  }

  List<String> get paragraphs {
    if (section.content.isEmpty) return const [];
    final parts = section.content.contains('\n\n')
        ? section.content.split('\n\n')
        : section.content.split('\n');
    return parts.where((p) => p.trim().isNotEmpty).toList();
  }
}
