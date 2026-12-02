import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../routes/app_routes.dart';
import '../models/faq_item_model.dart';

class HelpFaqsController extends GetxController {
  List<String> categories = ['All'];
  String selectedCategory = 'All';
  String searchQuery = '';
  bool isLoading = false;
  final TextEditingController searchTextController = TextEditingController();
  final Set<int> expandedItemIds = {};

  List<FaqItemModel> allFaqs = [];

  @override
  void onInit() {
    super.onInit();
    fetchFaqs();
  }

  Future<void> fetchFaqs() async {
    isLoading = true;
    update();

    final results = await Future.wait([
      ApiClient.get(ApiEndpoints.faqCategories),
      ApiClient.get(ApiEndpoints.faqs),
    ]);

    if (results[0].success && results[0].data is List) {
      final cats = (results[0].data as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => e['name'] as String? ?? '')
          .where((s) => s.isNotEmpty)
          .toList();
      categories = ['All', ...cats];
    }

    if (results[1].success && results[1].data is List) {
      final list = (results[1].data as List).whereType<Map<String, dynamic>>().toList();
      allFaqs = list.asMap().entries.map((e) {
        final json = e.value;
        final cat = json['category'];
        final catName = cat is Map<String, dynamic>
            ? (cat['name'] as String? ?? 'General')
            : (cat?.toString() ?? 'General');
        return FaqItemModel(
          id: e.key + 1,
          question: json['question'] as String? ?? '',
          answer: json['answer'] as String? ?? '',
          category: catName,
        );
      }).toList();
    }

    isLoading = false;
    update();
  }

  List<FaqItemModel> get filteredFaqs {
    return allFaqs.where((faq) {
      final matchesCategory =
          selectedCategory == 'All' || faq.category == selectedCategory;
      final query = searchQuery.trim().toLowerCase();
      final matchesSearch = query.isEmpty ||
          faq.question.toLowerCase().contains(query) ||
          faq.answer.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void selectCategory(String category) {
    if (selectedCategory == category) return;
    selectedCategory = category;
    update();
  }

  void updateSearchQuery(String query) {
    searchQuery = query;
    update();
  }

  void clearSearch() {
    searchQuery = '';
    searchTextController.clear();
    update();
  }

  void toggleExpand(int id) {
    if (expandedItemIds.contains(id)) {
      expandedItemIds.remove(id);
    } else {
      expandedItemIds.add(id);
    }
    update();
  }

  bool isExpanded(int id) => expandedItemIds.contains(id);

  void contactSupport() => Get.toNamed(AppRoutes.contactSupport);

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }
}
