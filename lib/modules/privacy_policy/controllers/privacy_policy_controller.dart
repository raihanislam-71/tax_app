import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/privacy_policy_model.dart';

class PrivacyPolicyController extends GetxController {
  PrivacyPolicyModel section = const PrivacyPolicyModel(
    title: 'Privacy Policy',
    content: 'Loading...',
  );

  @override
  void onInit() {
    super.onInit();
    fetchPrivacy();
  }

  Future<void> fetchPrivacy() async {
    final res = await ApiClient.get(ApiEndpoints.contentPrivacy, withAuth: false);
    if (res.success && res.data is Map<String, dynamic>) {
      final data = res.data as Map<String, dynamic>;
      section = PrivacyPolicyModel(
        title: data['title'] as String? ?? 'Privacy Policy',
        content: data['content'] as String? ?? '',
      );
      update();
    }
  }

  List<String> get paragraphs =>
      section.content.split('\n\n').where((p) => p.trim().isNotEmpty).toList();
}
