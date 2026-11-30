import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/fax_history_item_model.dart';

class FaxHistoryController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  bool isSearching = false;
  bool isLoading = false;
  String selectedFilter = 'All';

  List<FaxHistoryItemModel> allItems = [];

  @override
  void onInit() {
    super.onInit();
    fetchFaxes();
  }

  Future<void> fetchFaxes() async {
    isLoading = true;
    update();

    final res = await ApiClient.get(
      ApiEndpoints.faxes,
      query: {'status': 'all', 'page': 1, 'limit': 20},
    );

    isLoading = false;
    if (res.success && res.data is List) {
      allItems = (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(FaxHistoryItemModel.fromJson)
          .toList();
    }
    update();
  }

  int get totalCount => allItems.length;
  int get deliveredCount =>
      allItems.where((i) => i.status == FaxStatus.delivered).length;
  int get sendingCount =>
      allItems.where((i) => i.status == FaxStatus.sending).length;
  int get failedCount =>
      allItems.where((i) => i.status == FaxStatus.failed).length;

  List<String> get filterTabs => [
        'All ($totalCount)',
        'Delivered ($deliveredCount)',
        'Sending ($sendingCount)',
        'Failed ($failedCount)',
      ];

  void setFilter(String filterKey) {
    selectedFilter = filterKey;
    update();
  }

  void toggleSearch() {
    isSearching = !isSearching;
    if (!isSearching) {
      searchController.clear();
    }
    update();
  }

  void onSearchChanged(String query) => update();

  List<FaxHistoryItemModel> get filteredItems {
    final query = searchController.text.trim().toLowerCase();
    return allItems.where((item) {
      final matchesFilter = switch (selectedFilter) {
        'Delivered' => item.status == FaxStatus.delivered,
        'Sending' => item.status == FaxStatus.sending,
        'Failed' => item.status == FaxStatus.failed,
        _ => true,
      };

      if (!matchesFilter) return false;
      if (query.isEmpty) return true;

      return item.fileName.toLowerCase().contains(query) ||
          item.recipient.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
