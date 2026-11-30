import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../documents/controllers/documents_controller.dart';
import '../models/fax_models.dart';

class FaxController extends GetxController {
  int selectedDocTab = 0;
  int selectedDocIndex = 0;
  int historyFilterIndex = 0;
  bool isSearchingHistory = false;
  bool isLoading = false;
  String historySearchQuery = '';

  String? selectedDocumentId;
  String recipientName = 'IRS Tax Center';
  String faxNumber = '+18552151627';
  String additionalNote = '';
  double sendingProgress = 0.65;

  final List<String> historyFilters = const [
    'All',
    'Delivered',
    'Sending',
    'Failed',
  ];

  List<FaxHistoryItem> historyItems = [];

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
      historyItems = (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(FaxHistoryItem.fromJson)
          .toList();
    }
    update();
  }

  List<FaxHistoryItem> get filteredHistory {
    final byStatus = switch (historyFilterIndex) {
      1 => historyItems.where((e) => e.status == FaxStatus.delivered),
      2 => historyItems.where((e) => e.status == FaxStatus.sending),
      3 => historyItems.where((e) => e.status == FaxStatus.failed),
      _ => historyItems,
    };
    final q = historySearchQuery.trim().toLowerCase();
    if (q.isEmpty) return byStatus.toList();
    return byStatus
        .where((e) =>
            e.title.toLowerCase().contains(q) ||
            e.recipient.toLowerCase().contains(q))
        .toList();
  }

  String historyFilterLabel(int index) {
    final count = switch (index) {
      1 => historyItems.where((e) => e.status == FaxStatus.delivered).length,
      2 => historyItems.where((e) => e.status == FaxStatus.sending).length,
      3 => historyItems.where((e) => e.status == FaxStatus.failed).length,
      _ => historyItems.length,
    };
    return '${historyFilters[index]} ($count)';
  }

  void toggleHistorySearch() {
    isSearchingHistory = !isSearchingHistory;
    if (!isSearchingHistory) historySearchQuery = '';
    update();
  }

  void setHistorySearchQuery(String query) {
    historySearchQuery = query;
    update();
  }

  void selectDocTab(int index) {
    selectedDocTab = index;
    update();
  }

  void selectDoc(int index) {
    selectedDocIndex = index;
    if (Get.isRegistered<DocumentsController>()) {
      final docs = Get.find<DocumentsController>().documents;
      if (index >= 0 && index < docs.length) {
        selectedDocumentId = docs[index].id;
      }
    }
    update();
  }

  void selectHistoryFilter(int index) {
    historyFilterIndex = index;
    update();
  }

  Future<void> submitFaxDetails({
    required String name,
    required String number,
    required String note,
  }) async {
    if (name.trim().isEmpty || number.trim().isEmpty) {
      AppSnackbar.showError(
        title: 'Add Fax Details',
        message: 'Please enter recipient name and fax number.',
      );
      return;
    }
    recipientName = name.trim();
    faxNumber = number.trim();
    additionalNote = note.trim();
    await startSendingFax();
  }

  Future<void> startSendingFax() async {
    sendingProgress = 0.5;
    Get.toNamed(AppRoutes.sendingFax);

    final docId = selectedDocumentId ??
        (Get.isRegistered<DocumentsController>() &&
                Get.find<DocumentsController>().documents.isNotEmpty
            ? Get.find<DocumentsController>().documents.first.id
            : '');

    final res = await ApiClient.post(
      ApiEndpoints.faxes,
      body: {
        if (docId.isNotEmpty) 'documentId': docId,
        'recipientName': recipientName,
        'faxNumber': faxNumber,
        if (additionalNote.isNotEmpty) 'note': additionalNote,
      },
    );

    if (res.success) {
      sendingProgress = 1.0;
      update();
      await fetchFaxes();
      Get.offNamed(AppRoutes.faxSent);
    } else {
      Get.offNamed(AppRoutes.faxFailed);
      AppSnackbar.showError(
        title: 'Fax Failed',
        message: res.message.isNotEmpty ? res.message : 'Unable to send fax.',
      );
    }
  }

  Future<void> retryFax(String faxId) async {
    final res = await ApiClient.post(ApiEndpoints.faxRetry(faxId));
    if (res.success) {
      await fetchFaxes();
      AppSnackbar.showSuccess(title: 'Fax', message: 'Fax retry initiated.');
    } else {
      AppSnackbar.showError(
        title: 'Fax',
        message: res.message.isNotEmpty ? res.message : 'Retry failed.',
      );
    }
  }
}
