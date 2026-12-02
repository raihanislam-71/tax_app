import 'dart:convert';
import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/pdf_downloader.dart';
import '../../../core/utils/pdf_generator.dart';
import '../../../routes/app_routes.dart';
import '../models/document_item_model.dart';
import '../models/editable_form_data.dart';
import '../widgets/documents_bottom_sheets.dart';

class DocumentsController extends GetxController {
  int selectedTabIndex = 0; // 0 = My Documents, 1 = IRS Forms
  int selectedIrsCategoryIndex = 0;
  String irsSearchQuery = '';
  String categorySearchQuery = '';
  String categoryDocsSearchQuery = '';
  bool isLoading = false;
  String? downloadingFormId;

  final List<String> irsCategories = const [
    'Popular',
    'Individual',
    'Business',
    'Payments',
  ];

  List<DocumentItemModel> documents = [];
  List<DocumentItemModel> irsForms = [];
  List<DocumentCategoryModel> documentCategories = [];

  static const String _editedFormsKey = 'edited_forms_v1';
  final Map<String, EditableFormData> _savedForms = {};

  @override
  void onInit() {
    super.onInit();
    _loadSavedForms();
    fetchAll();
  }

  Future<void> _loadSavedForms() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_editedFormsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      decoded.forEach((k, v) {
        if (v is Map<String, dynamic>) {
          _savedForms[k] = EditableFormData.fromJson(v);
        }
      });
    } catch (_) {}
  }

  EditableFormData? getSavedFormData({String? docId, required String title}) {
    if (docId != null && docId.isNotEmpty) {
      final byId = _savedForms['id:$docId'];
      if (byId != null) return byId.clone();
    }
    final byTitle = _savedForms['title:${title.trim().toLowerCase()}'];
    return byTitle?.clone();
  }

  Future<void> _persistFormData(EditableFormData formData, {String? docId}) async {
    final copy = formData.clone();
    _savedForms['title:${copy.title.trim().toLowerCase()}'] = copy;
    if (docId != null && docId.isNotEmpty) {
      _savedForms['id:$docId'] = copy;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        _savedForms.map((k, v) => MapEntry(k, v.toJson())),
      );
      await prefs.setString(_editedFormsKey, encoded);
    } catch (_) {}
  }

  Future<void> fetchAll() async {
    isLoading = true;
    update();

    final results = await Future.wait([
      ApiClient.get(ApiEndpoints.documents, query: {'page': 1, 'limit': 20}),
      ApiClient.get(ApiEndpoints.forms),
      ApiClient.get(ApiEndpoints.documentCategories),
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
    if (results[2].success && results[2].data is List) {
      documentCategories = (results[2].data as List)
          .whereType<Map<String, dynamic>>()
          .map(DocumentCategoryModel.fromJson)
          .toList();
    }

    isLoading = false;
    update();
  }

  List<DocumentItemModel> get filteredDocuments =>
      selectedTabIndex == 1 ? irsForms : documents;

  List<DocumentItemModel> get filteredIrsForms {
    var list = irsForms;
    if (selectedIrsCategoryIndex > 0 &&
        selectedIrsCategoryIndex < irsCategories.length) {
      final cat = irsCategories[selectedIrsCategoryIndex].toLowerCase();
      final byCat = list
          .where((e) =>
              e.category.toLowerCase().contains(cat) ||
              e.title.toLowerCase().contains(cat))
          .toList();
      if (byCat.isNotEmpty) list = byCat;
    }
    final q = irsSearchQuery.trim().toLowerCase();
    if (q.isEmpty) return list;
    return list
        .where((e) =>
            e.title.toLowerCase().contains(q) ||
            e.timestamp.toLowerCase().contains(q))
        .toList();
  }

  void setIrsSearchQuery(String query) {
    irsSearchQuery = query;
    update();
  }

  void selectIrsCategory(int index) {
    if (selectedIrsCategoryIndex == index) return;
    selectedIrsCategoryIndex = index;
    update();
    fetchIrsForms();
  }

  Future<void> fetchIrsForms() async {
    isLoading = true;
    update();
    final cat = selectedIrsCategoryIndex > 0 &&
            selectedIrsCategoryIndex < irsCategories.length
        ? irsCategories[selectedIrsCategoryIndex].toLowerCase()
        : '';
    final res = await ApiClient.get(
      ApiEndpoints.forms,
      query: {
        if (cat.isNotEmpty) 'category': cat,
        if (irsSearchQuery.trim().isNotEmpty) 'search': irsSearchQuery.trim(),
      },
    );
    if (res.success && res.data is List) {
      irsForms = (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(DocumentItemModel.fromFormJson)
          .toList();
    }
    isLoading = false;
    update();
  }

  Future<void> downloadIrsForm(DocumentItemModel form) async {
    if (downloadingFormId != null) return;
    downloadingFormId = form.id;
    update();
    try {
      String url = form.fileUrl;
      if (url.isEmpty && form.id.isNotEmpty) {
        final detailRes = await ApiClient.get(ApiEndpoints.formDetail(form.id));
        if (detailRes.success && detailRes.data is Map<String, dynamic>) {
          final d = detailRes.data as Map<String, dynamic>;
          url = (d['pdfUrl'] ??
                  d['fileUrl'] ??
                  d['downloadUrl'] ??
                  d['url'] ??
                  '')
              .toString();
        }
      }
      Uint8List? bytes;
      if (url.startsWith('http://') || url.startsWith('https://')) {
        try {
          final httpRes =
              await http.get(Uri.parse(url)).timeout(const Duration(seconds: 8));
          if (httpRes.statusCode >= 200 &&
              httpRes.statusCode < 300 &&
              httpRes.bodyBytes.isNotEmpty) {
            bytes = httpRes.bodyBytes;
          }
        } catch (_) {
          // Remote PDF fetch failed (e.g. CORS/network); fall back to local PDF bytes.
        }
      }
      bytes ??= buildPdfBytes(EditableFormData.forTitle(form.title));
      final saved = await savePdfToDevice(bytes, form.title);
      AppSnackbar.showSuccess(
        title: 'PDF Downloaded',
        message: '${form.title} saved ($saved).',
      );
    } catch (e) {
      AppSnackbar.showError(
        title: 'Download Failed',
        message: 'Could not download ${form.title}.',
      );
    } finally {
      downloadingFormId = null;
      update();
    }
  }

  List<DocumentCategoryModel> get filteredCategories {
    final q = categorySearchQuery.trim().toLowerCase();
    if (q.isEmpty) return documentCategories;
    return documentCategories
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.description.toLowerCase().contains(q))
        .toList();
  }

  void setCategorySearchQuery(String query) {
    categorySearchQuery = query;
    update();
  }

  void setCategoryDocsSearchQuery(String query) {
    categoryDocsSearchQuery = query;
    update();
  }

  List<DocumentItemModel> documentsForCategory(String categoryKey) {
    final key = categoryKey.toLowerCase();
    var list = documents.where((d) {
      final dc = d.category.toLowerCase();
      return dc == key || key.contains(dc) || dc.contains(key);
    }).toList();
    final q = categoryDocsSearchQuery.trim().toLowerCase();
    if (q.isEmpty) return list;
    return list.where((d) => d.title.toLowerCase().contains(q)).toList();
  }

  bool isFormSaved(String formId) =>
      documents.any((d) => d.id == formId || d.title.contains(formId));

  void selectTab(int index) {
    if (selectedTabIndex == index) return;
    selectedTabIndex = index;
    update();
  }

  Future<bool> uploadDocumentFile({
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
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
      fileBytes: fileBytes,
      fileName: fileName,
    );

    isLoading = false;
    if (res.success) {
      await fetchAll();
      return true;
    } else {
      update();
      AppSnackbar.showError(
        title: 'Documents',
        message: res.message.isNotEmpty ? res.message : 'Upload failed.',
      );
      return false;
    }
  }

  Future<EditableFormData?> loadFormDataFromServer(String docId) async {
    if (docId.isEmpty) return null;
    try {
      final res = await ApiClient.get(ApiEndpoints.documentUrl(docId));
      if (!res.success || res.data is! Map) return null;
      final url = ((res.data as Map)['url'] ?? '').toString();
      if (!url.startsWith('http://') && !url.startsWith('https://')) return null;
      final httpRes = await http
          .get(Uri.parse(url), headers: {'ngrok-skip-browser-warning': 'true'})
          .timeout(const Duration(seconds: 10));
      if (httpRes.statusCode >= 200 && httpRes.statusCode < 300 && httpRes.bodyBytes.isNotEmpty) {
        final extracted = extractFormDataFromPdf(httpRes.bodyBytes);
        if (extracted != null) {
          await _persistFormData(extracted, docId: docId);
          return extracted;
        }
      }
    } catch (_) {}
    return null;
  }

  Future<String?> saveEditedPdfToDocuments({
    required Uint8List bytes,
    required EditableFormData formData,
    String category = 'other',
    String? docId,
    String? originalTitle,
  }) async {
    final name = formData.title.trim().isNotEmpty
        ? formData.title.trim()
        : 'Edited Document';
    final cleanName = '${name.replaceAll(RegExp(r'[^\w.\-]+'), '_')}.pdf';

    if (docId != null && docId.isNotEmpty) {
      final res = await ApiClient.multipart(
        'PUT',
        ApiEndpoints.documentFile(docId),
        fields: {'asCopy': 'false'},
        fileField: 'file',
        fileBytes: bytes,
        fileName: cleanName,
      );
      if (res.success) {
        if (originalTitle == null || name != originalTitle.trim()) {
          await ApiClient.patch(
            ApiEndpoints.documentDetail(docId),
            body: {'name': name},
          );
        }
        await _persistFormData(formData, docId: docId);
        await fetchAll();
        return null;
      }
      return res.message.isNotEmpty
          ? res.message
          : 'Could not save changes to server.';
    }

    final res = await ApiClient.multipart(
      'POST',
      ApiEndpoints.documents,
      fields: {'category': category, 'name': name},
      fileField: 'file',
      fileBytes: bytes,
      fileName: cleanName,
    );
    if (res.success) {
      final returnedId = res.data is Map<String, dynamic>
          ? (res.data as Map<String, dynamic>)['id']?.toString()
          : null;
      await _persistFormData(formData, docId: returnedId);
      await fetchAll();
      return null;
    }
    return res.message.isNotEmpty
        ? res.message
        : 'Could not save changes to server.';
  }

  Future<String?> saveCopyPdfToDocuments({
    required Uint8List bytes,
    required EditableFormData formData,
    String category = 'other',
    String? docId,
  }) async {
    final baseName = formData.title.trim().isNotEmpty
        ? formData.title.trim()
        : 'Edited Document';
    final copyName = baseName.toLowerCase().endsWith('(copy)')
        ? baseName
        : '$baseName (Copy)';
    final cleanName = '${copyName.replaceAll(RegExp(r'[^\w.\-]+'), '_')}.pdf';

    final res = await ApiClient.multipart(
      'POST',
      ApiEndpoints.documents,
      fields: {'category': category, 'name': copyName},
      fileField: 'file',
      fileBytes: bytes,
      fileName: cleanName,
    );

    if (res.success) {
      final map = res.data is Map ? Map<String, dynamic>.from(res.data as Map) : null;
      final copyId = map?['id']?.toString() ??
          (map?['document'] is Map ? (map?['document'] as Map)['id']?.toString() : null);
      await _persistFormData(formData, docId: copyId);
      await fetchAll();
      return null;
    }
    return res.message.isNotEmpty
        ? res.message
        : 'Could not save copy to server.';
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

  Future<void> renameDocument(DocumentItemModel doc, String newName) async {
    if (!doc.id.startsWith('copy_') && doc.id.isNotEmpty && !doc.isIrsForm) {
      await ApiClient.patch(
        ApiEndpoints.documentDetail(doc.id),
        body: {'name': newName},
      );
    }
    documents = documents.map((e) {
      if (e.id != doc.id) return e;
      return DocumentItemModel(
        id: e.id,
        title: newName,
        timestamp: e.timestamp,
        isIrsForm: e.isIrsForm,
        category: e.category,
      );
    }).toList();
    update();
    AppSnackbar.showSuccess(title: 'Renamed', message: 'Renamed to $newName.');
  }

  void openDocumentMenu(DocumentItemModel doc) {
    if (doc.isIrsForm) {
      saveFormToDocuments(doc.id);
    } else {
      openDeleteSheet(doc);
    }
  }

  void openUploadSheet({String category = 'other'}) {
    Get.bottomSheet(
      UploadDocumentSheet(
        onUploadFile: (picked) async {
          final ok = await uploadDocumentFile(
            filePath: picked.path,
            fileBytes: picked.bytes,
            fileName: picked.name,
            category: category,
            name: picked.name,
          );
          if (ok) {
            Future.delayed(
              const Duration(milliseconds: 250),
              () => openUploadSuccessSheet(category: category),
            );
          }
          return ok;
        },
      ),
      isScrollControlled: true,
    );
  }

  void openUploadSuccessSheet({String category = 'other'}) {
    Get.bottomSheet(
      DocumentsStatusSheet(
        imageAsset: AppAssets.uploadSuccess3d,
        title: 'Upload Successful!',
        subtitle: 'Your Document has been uploaded successfully',
        primaryLabel: 'Upload Another',
        onPrimaryTap: () {
          Get.back();
          openUploadSheet(category: category);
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
            AppSnackbar.showDelete(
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
