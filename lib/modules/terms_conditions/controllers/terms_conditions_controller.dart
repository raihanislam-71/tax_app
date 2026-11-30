import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/terms_section_model.dart';

class TermsConditionsController extends GetxController {
  TermsSectionModel section = const TermsSectionModel(
    title: 'Terms & Conditions',
    content: 'Loading...',
  );

  @override
  void onInit() {
    super.onInit();
    fetchTerms();
  }

  Future<void> fetchTerms() async {
    final res = await ApiClient.get(ApiEndpoints.contentTerms, withAuth: false);
    if (res.success && res.data is Map<String, dynamic>) {
      final data = res.data as Map<String, dynamic>;
      section = TermsSectionModel(
        title: data['title'] as String? ?? 'Terms & Conditions',
        content: data['content'] as String? ?? '',
      );
      update();
    }
  }

  List<String> get paragraphs =>
      section.content.split('\n\n').where((p) => p.trim().isNotEmpty).toList();
}
