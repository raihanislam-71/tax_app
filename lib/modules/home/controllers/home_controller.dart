import 'dart:async';
import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/token_storage.dart';
import '../../ai_chat/controllers/ai_chat_controller.dart';
import '../../notifications/controllers/notifications_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../models/home_models.dart';

class HomeController extends GetxController {
  String questionText = '';

  String userName = 'User';
  int notificationCount = 0;
  PlanBannerModel planBanner = const PlanBannerModel();
  bool isLoading = false;

  int selectedCategoryIndex = 0;
  int currentNavIndex = 0;

  List<String> suggestionChips = [
    'How can I reduce my income tax?',
    'Tax deduction?',
  ];

  List<String> resourceCategories = ['All'];
  List<RecentActivityModel> recentActivities = [];
  List<TaxResourceModel> allResources = [];
  Timer? _notifTimer;

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    if (arguments is Map && arguments['tabIndex'] is int) {
      currentNavIndex = arguments['tabIndex'] as int;
    }
    fetchHome();
    _notifTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => refreshNotificationCount(),
    );
  }

  Future<void> refreshNotificationCount() async {
    if (!TokenStorage.isLoggedIn) return;
    final res = await ApiClient.get(
      ApiEndpoints.notifications,
      query: {'type': 'all', 'page': 1, 'limit': 50},
    );
    if (!res.success || res.data is! List) return;
    try {
      final unread = (res.data as List)
          .whereType<Map<String, dynamic>>()
          .where((e) => e['isRead'] != true && e['read'] != true)
          .length;
      if (unread != notificationCount) {
        notificationCount = unread;
        update();
        if (Get.isRegistered<NotificationsController>()) {
          Get.find<NotificationsController>().fetchNotifications();
        }
      }
      if (Get.isRegistered<ProfileController>()) {
        final profile = Get.find<ProfileController>();
        if (profile.unreadNotifications != unread) {
          profile.unreadNotifications = unread;
          profile.update();
        }
      }
    } catch (_) {}
  }

  Future<void> fetchHome() async {
    isLoading = true;
    update();

    final results = await Future.wait([
      ApiClient.get(ApiEndpoints.home),
      ApiClient.get(ApiEndpoints.chats, query: {'range': 'all', 'page': 1, 'limit': 5}),
      ApiClient.get(ApiEndpoints.articleCategories),
      ApiClient.get(ApiEndpoints.articles, query: {'page': 1, 'limit': 10}),
      ApiClient.get(ApiEndpoints.notifications, query: {'type': 'all', 'page': 1, 'limit': 50}),
      ApiClient.get(ApiEndpoints.subscription),
    ]);

    final homeRes = results[0];
    final chatsRes = results[1];
    final catsRes = results[2];
    final articlesRes = results[3];
    final notifRes = results[4];
    final subRes = results[5];

    if (homeRes.success && homeRes.data is Map<String, dynamic>) {
      try {
        final data = homeRes.data as Map<String, dynamic>;
        final greeting = data['greeting']?.toString() ?? '';
        if (greeting.isNotEmpty) {
          userName = greeting.replaceFirst(RegExp(r'^Hi,\s*', caseSensitive: false), '');
        } else if (data['user'] is Map<String, dynamic>) {
          final full = (data['user'] as Map<String, dynamic>)['fullName']?.toString() ?? '';
          if (full.isNotEmpty) userName = full;
        }
        final unread = data['unreadNotifications'] ??
            data['unreadCount'] ??
            data['notificationCount'];
        if (unread is int) notificationCount = unread;

        final subMap = subRes.success && subRes.data is Map<String, dynamic>
            ? subRes.data as Map<String, dynamic>
            : null;
        final banner = data['planBanner'] as Map<String, dynamic>?;
        if (banner != null) {
          planBanner = PlanBannerModel.fromJson(banner, subscription: subMap);
        } else if (subMap != null) {
          planBanner = PlanBannerModel.fromJson(const {}, subscription: subMap);
        }

        final suggestionsRaw = data['suggestions'] as List<dynamic>?;
        if (suggestionsRaw != null && suggestionsRaw.isNotEmpty) {
          suggestionChips = suggestionsRaw
              .map((e) => e is Map ? (e['text'] ?? e['title'] ?? '').toString() : e.toString())
              .where((s) => s.isNotEmpty)
              .toList();
        }

        final chatsRaw = data['recentChats'] as List<dynamic>?;
        if (chatsRaw != null && chatsRaw.isNotEmpty) {
          recentActivities = chatsRaw
              .whereType<Map<String, dynamic>>()
              .map(RecentActivityModel.fromJson)
              .take(2)
              .toList();
        }

        final catsRaw = data['articleCategories'] as List<dynamic>?;
        if (catsRaw != null && catsRaw.isNotEmpty) {
          final names = catsRaw
              .whereType<Map<String, dynamic>>()
              .map((e) => e['name']?.toString() ?? '')
              .where((s) => s.isNotEmpty)
              .toList();
          if (names.isNotEmpty) resourceCategories = ['All', ...names];
        }

        final articlesRaw = data['articles'] as List<dynamic>?;
        if (articlesRaw != null && articlesRaw.isNotEmpty) {
          allResources = articlesRaw
              .whereType<Map<String, dynamic>>()
              .map((e) => TaxResourceModel.fromJson(e, fallbackAsset: AppAssets.taxResource2))
              .toList();
        }
      } catch (_) {}
    }

    if (recentActivities.isEmpty && chatsRes.success && chatsRes.data is List) {
      try {
        recentActivities = (chatsRes.data as List)
            .whereType<Map<String, dynamic>>()
            .map(RecentActivityModel.fromJson)
            .take(2)
            .toList();
      } catch (_) {}
    }

    if (resourceCategories.length <= 1 && catsRes.success && catsRes.data is List) {
      try {
        final names = (catsRes.data as List)
            .whereType<Map<String, dynamic>>()
            .map((e) => e['name']?.toString() ?? '')
            .where((s) => s.isNotEmpty)
            .toList();
        if (names.isNotEmpty) resourceCategories = ['All', ...names];
      } catch (_) {}
    }

    if (allResources.isEmpty && articlesRes.success && articlesRes.data is List) {
      try {
        allResources = (articlesRes.data as List)
            .whereType<Map<String, dynamic>>()
            .map((e) => TaxResourceModel.fromJson(e, fallbackAsset: AppAssets.taxResource2))
            .toList();
      } catch (_) {}
    }

    if (notifRes.success && notifRes.data is List) {
      try {
        final unreadCount = (notifRes.data as List)
            .whereType<Map<String, dynamic>>()
            .where((e) => e['isRead'] != true && e['read'] != true)
            .length;
        if (notificationCount == 0 || unreadCount > 0) {
          notificationCount = unreadCount;
        }
      } catch (_) {}
    }

    isLoading = false;
    update();
  }

  List<TaxResourceModel> get filteredResources {
    if (selectedCategoryIndex == 0 ||
        selectedCategoryIndex >= resourceCategories.length) {
      return allResources.take(2).toList();
    }
    final selected = resourceCategories[selectedCategoryIndex].toLowerCase();
    final matches = allResources.where((item) {
      return item.category.toLowerCase().contains(selected) ||
          item.tag.toLowerCase().contains(selected);
    }).toList();
    return (matches.isEmpty ? allResources : matches).take(2).toList();
  }

  void selectCategory(int index) {
    if (selectedCategoryIndex == index) return;
    selectedCategoryIndex = index;
    update();
  }

  void updateQuestionText(String text) {
    questionText = text;
  }

  void selectSuggestion(String text) {
    questionText = text;
    update();
  }

  void submitQuestion() {
    final query = questionText.trim();
    if (query.isEmpty) {
      changeNavIndex(4);
      return;
    }
    questionText = '';
    update();
    AiChatController.openChat(arguments: query);
  }

  void changeNavIndex(int index) {
    if (currentNavIndex == index) return;
    currentNavIndex = index;
    update();
  }

  @override
  void onClose() {
    _notifTimer?.cancel();
    super.onClose();
  }
}
