import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/network/api_client.dart';
import '../../../routes/app_routes.dart';
import '../models/home_models.dart';

class HomeController extends GetxController {
  final TextEditingController questionController = TextEditingController();

  String userName = 'User';
  int notificationCount = 0;
  String trialRemaining = 'Free Plan';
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

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    if (arguments is Map && arguments['tabIndex'] is int) {
      currentNavIndex = arguments['tabIndex'] as int;
    }
    fetchHome();
  }

  Future<void> fetchHome() async {
    isLoading = true;
    update();

    final res = await ApiClient.get(ApiEndpoints.home);
    isLoading = false;

    if (res.success && res.data is Map<String, dynamic>) {
      final data = res.data as Map<String, dynamic>;
      final greeting = data['greeting'] as String? ?? '';
      if (greeting.isNotEmpty) {
        userName = greeting.replaceFirst(RegExp(r'^Hi,\s*', caseSensitive: false), '');
      }
      notificationCount = data['unreadNotifications'] as int? ?? 0;

      final banner = data['planBanner'] as Map<String, dynamic>?;
      if (banner != null) {
        trialRemaining = banner['subtitle'] as String? ??
            banner['title'] as String? ??
            'Free Plan';
      }

      final suggestionsRaw = data['suggestions'] as List<dynamic>?;
      if (suggestionsRaw != null && suggestionsRaw.isNotEmpty) {
        suggestionChips = suggestionsRaw
            .map((e) => e is Map ? (e['text'] ?? e['title'] ?? '').toString() : e.toString())
            .where((s) => s.isNotEmpty)
            .toList();
      }

      final chatsRaw = data['recentChats'] as List<dynamic>?;
      if (chatsRaw != null) {
        recentActivities = chatsRaw
            .whereType<Map<String, dynamic>>()
            .map(RecentActivityModel.fromJson)
            .toList();
      }

      final catsRaw = data['articleCategories'] as List<dynamic>?;
      if (catsRaw != null) {
        final names = catsRaw
            .whereType<Map<String, dynamic>>()
            .map((e) => e['name'] as String? ?? '')
            .where((s) => s.isNotEmpty)
            .toList();
        resourceCategories = ['All', ...names];
      }

      final articlesRaw = data['articles'] as List<dynamic>?;
      if (articlesRaw != null) {
        allResources = articlesRaw
            .whereType<Map<String, dynamic>>()
            .map((e) => TaxResourceModel.fromJson(e, fallbackAsset: AppAssets.taxResource2))
            .toList();
      }
    }
    update();
  }

  List<TaxResourceModel> get filteredResources {
    if (selectedCategoryIndex == 0 ||
        selectedCategoryIndex >= resourceCategories.length) {
      return allResources;
    }
    final selected = resourceCategories[selectedCategoryIndex].toLowerCase();
    final matches = allResources.where((item) {
      return item.category.toLowerCase().contains(selected) ||
          item.tag.toLowerCase().contains(selected);
    }).toList();
    return matches.isEmpty ? allResources : matches;
  }

  void selectCategory(int index) {
    if (selectedCategoryIndex == index) return;
    selectedCategoryIndex = index;
    update();
  }

  void selectSuggestion(String text) {
    questionController.text = text;
    update();
  }

  void submitQuestion() {
    final query = questionController.text.trim();
    if (query.isEmpty) {
      changeNavIndex(4);
      return;
    }
    questionController.clear();
    Get.toNamed(AppRoutes.aiChat, arguments: query);
  }

  void changeNavIndex(int index) {
    if (currentNavIndex == index) return;
    currentNavIndex = index;
    update();
  }

  @override
  void onClose() {
    questionController.dispose();
    super.onClose();
  }
}
