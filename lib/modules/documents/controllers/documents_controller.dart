import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../models/document_item_model.dart';
import '../widgets/documents_bottom_sheets.dart';

class DocumentsController extends GetxController {
  int selectedTabIndex = 0; // 0 = My Documents, 1 = IRS Forms
  bool isLoading = false;

  List<DocumentItemModel> documents = [];
  List<DocumentItemModel> irsForms = [];

  @override
  void onInit() {
    super.onInit();
    fetchAll();
  }

  Future<void> fetchAll() async {
    isLoading = true;
    update();

    final results = await Future.wait([
      ApiClient.get(ApiEndpoints.documents, query: {'page': 1, 'limit': 20}),
      ApiClient.get(ApiEndpoints.forms),
    ]);

    if (results[0].success && results[0].data is List) {
      documents = (results[0].data as List)
          .whereType<Map<String, dynamic>>()
          .map(DocumentItemModel.fromDocumentJson)
          .toList();
    }
    if (results[1].success && results[1].data is List) {
      irsForms = (results[1].data as List)
          .whereType<Map<String, dynamic>>()
          .map(DocumentItemModel.fromFormJson)
          .toList();
    }

    isLoading = false;
    update();
  }

  List<DocumentItemModel> get filteredDocuments =>
      selectedTabIndex == 1 ? irsForms : documents;

  void selectTab(int index) {
    if (selectedTabIndex == index) return;
    selectedTabIndex = index;
    update();
  }

  Future<void> uploadDocumentFile({
    required String filePath,
    String category = 'other',
    String? name,
  }) async {
    isLoading = true;
    update();

    final res = await ApiClient.multipart(
      'POST',
      ApiEndpoints.documents,
      fields: {
        'category': category,
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      },
      fileField: 'file',
      filePath: filePath,
    );

    isLoading = false;
    if (res.success) {
      await fetchAll();
      openUploadSuccessSheet();
    } else {
      update();
      AppSnackbar.showError(
        title: 'Documents',
        message: res.message.isNotEmpty ? res.message : 'Upload failed.',
      );
    }
  }

  Future<void> saveFormToDocuments(String formId) async {
    final res = await ApiClient.post(
      ApiEndpoints.formSave(formId),
      body: {'category': 'other'},
    );
    if (res.success) {
      await fetchAll();
      AppSnackbar.showSuccess(
        title: 'IRS Form',
        message: 'Form saved to My Documents.',
      );
    } else {
      AppSnackbar.showError(
        title: 'IRS Form',
        message: res.message.isNotEmpty ? res.message : 'Failed to save form.',
      );
    }
  }

  void sendFax() => Get.toNamed(AppRoutes.sendFax);

  void openDocumentMenu(DocumentItemModel doc) {
    if (doc.isIrsForm) {
      saveFormToDocuments(doc.id);
    } else {
      openDeleteSheet(doc);
    }
  }

  void openUploadSheet() {
    Get.bottomSheet(
      UploadDocumentSheet(
        onUpload: () {
          Get.back();
          AppSnackbar.showSuccess(
            title: 'Documents',
            message: 'Select a PDF, JPG, or PNG file to upload.',
          );
        },
      ),
      isScrollControlled: true,
    );
  }

  void openUploadSuccessSheet() {
    Get.bottomSheet(
      DocumentsStatusSheet(
        imageAsset: AppAssets.uploadSuccess3d,
        title: 'Upload Successful!',
        subtitle: 'Your Document has been uploaded successfully',
        primaryLabel: 'Upload Another',
        onPrimaryTap: () {
          Get.back();
          openUploadSheet();
        },
      ),
    );
  }

  void openDeleteSheet(DocumentItemModel doc) {
    Get.bottomSheet(
      DocumentsStatusSheet(
        imageAsset: AppAssets.delete3dIcon,
        title: 'Delete Documents',
        subtitle:
            'Are you sure you want to delete this document? This action cannot be undone.',
        primaryLabel: 'Delete',
        onPrimaryTap: () async {
          Get.back();
          final res =
              await ApiClient.delete(ApiEndpoints.documentDetail(doc.id));
          if (res.success) {
            documents = documents.where((e) => e.id != doc.id).toList();
            update();
            AppSnackbar.showSuccess(
              title: 'Deleted',
              message: '${doc.title} removed.',
            );
          } else {
            AppSnackbar.showError(
              title: 'Documents',
              message:
                  res.message.isNotEmpty ? res.message : 'Delete failed.',
            );
          }
        },
      ),
    );
  }
}
