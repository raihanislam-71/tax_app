import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../home/controllers/home_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../models/notification_model.dart';

class NotificationsController extends GetxController {
  int selectedFilterIndex = 0;
  bool isSearchVisible = false;
  bool isLoading = false;
  String searchQuery = '';

  final List<String> filters = const [
    'All',
    'Subscription',
    'Fax',
    'Updates',
  ];

  List<NotificationModel> notifications = [];

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    isLoading = true;
    update();

    final type = selectedFilterIndex == 0
        ? 'all'
        : filters[selectedFilterIndex].toLowerCase();
    final res = await ApiClient.get(
      ApiEndpoints.notifications,
      query: {'type': type, 'page': 1, 'limit': 20},
    );

    isLoading = false;
    if (res.success && res.data is List) {
      notifications = (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(NotificationModel.fromJson)
          .toList();
      if (selectedFilterIndex == 0) {
        _syncUnreadCount(notifications.where((e) => e.isUnread).length);
      }
    }
    update();
  }

  void _syncUnreadCount(int count) {
    if (Get.isRegistered<HomeController>()) {
      final home = Get.find<HomeController>();
      home.notificationCount = count;
      home.update();
    }
    if (Get.isRegistered<ProfileController>()) {
      final profile = Get.find<ProfileController>();
      profile.unreadNotifications = count;
      profile.update();
    }
  }

  List<NotificationModel> get filteredNotifications {
    final targetCat = filters[selectedFilterIndex].toLowerCase();
    var list = selectedFilterIndex == 0
        ? notifications
        : notifications
            .where((item) => item.category.toLowerCase() == targetCat)
            .toList();

    final query = searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((item) {
        return item.title.toLowerCase().contains(query) ||
            item.description.toLowerCase().contains(query);
      }).toList();
    }
    return list;
  }

  void toggleSearch() {
    isSearchVisible = !isSearchVisible;
    if (!isSearchVisible) searchQuery = '';
    update();
  }

  void closeSearch() {
    if (!isSearchVisible) return;
    isSearchVisible = false;
    searchQuery = '';
    update();
  }

  void updateSearchQuery(String value) {
    searchQuery = value;
    update();
  }

  Future<void> markAllAsRead() async {
    notifications = notifications
        .map((item) => item.isUnread ? item.copyWith(isUnread: false) : item)
        .toList();
    _syncUnreadCount(0);
    update();
    await ApiClient.post(ApiEndpoints.notificationsReadAll);
  }

  void selectFilter(int index) {
    if (selectedFilterIndex == index) return;
    selectedFilterIndex = index;
    fetchNotifications();
  }

  Future<void> markAsRead(NotificationModel target) async {
    final index = notifications.indexOf(target);
    if (index == -1 || !notifications[index].isUnread) return;
    final updated = List<NotificationModel>.from(notifications);
    updated[index] = updated[index].copyWith(isUnread: false);
    notifications = updated;
    if (selectedFilterIndex == 0) {
      _syncUnreadCount(notifications.where((e) => e.isUnread).length);
    } else if (Get.isRegistered<HomeController>()) {
      final home = Get.find<HomeController>();
      if (home.notificationCount > 0) {
        _syncUnreadCount(home.notificationCount - 1);
      }
    }
    update();

    if (target.id.isNotEmpty) {
      await ApiClient.patch(ApiEndpoints.notificationRead(target.id));
    }
  }
}
