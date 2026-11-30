import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../routes/app_routes.dart';
import '../../home/models/home_models.dart';

class NewChatController extends GetxController {
  int credits = 0;
  bool isLoading = false;
  List<RecentActivityModel> recentActivities = [];

  @override
  void onInit() {
    super.onInit();
    fetchRecent();
  }

  Future<void> fetchRecent() async {
    isLoading = true;
    update();

    final res = await ApiClient.get(ApiEndpoints.home);
    isLoading = false;

    if (res.success && res.data is Map<String, dynamic>) {
      final data = res.data as Map<String, dynamic>;
      final usage = data['usage'] as Map<String, dynamic>?;
      if (usage != null) {
        credits = usage['chatsLeft'] as int? ?? 0;
      }
      final chatsRaw = data['recentChats'] as List<dynamic>?;
      if (chatsRaw != null) {
        recentActivities = chatsRaw
            .whereType<Map<String, dynamic>>()
            .map(RecentActivityModel.fromJson)
            .toList();
      }
    }
    update();
  }

  void startNewChat() => Get.toNamed(AppRoutes.aiChat);

  void seeAllActivities() => Get.toNamed(AppRoutes.chatHistory);
}
