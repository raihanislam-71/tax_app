import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/terms_section_model.dart';

class TermsConditionsController extends GetxController {
  bool isLoading = true;
  TermsSectionModel section = const TermsSectionModel(
    title: 'Terms & Conditions',
    content: '',
  );

  @override
  void onInit() {
    super.onInit();
    fetchTerms();
  }

  Future<void> fetchTerms() async {
    isLoading = true;
    update();

    final res = await ApiClient.get(ApiEndpoints.contentTerms, withAuth: false);
    isLoading = false;

    final parsed = _extractContent(res.data, fallbackTitle: 'Terms & Conditions');
    if (res.success && parsed.content.isNotEmpty) {
      section = parsed;
    } else if (section.content.isEmpty) {
      section = const TermsSectionModel(
        title: 'Terms & Conditions',
        content: 'Unable to load Terms & Conditions right now. Pull down to retry.',
      );
    }
    update();
  }

  TermsSectionModel _extractContent(dynamic raw, {required String fallbackTitle}) {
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
    return TermsSectionModel(title: title, content: cleaned);
  }

  List<String> get paragraphs {
    if (section.content.isEmpty) return const [];
    final parts = section.content.contains('\n\n')
        ? section.content.split('\n\n')
        : section.content.split('\n');
    return parts.where((p) => p.trim().isNotEmpty).toList();
  }
}
