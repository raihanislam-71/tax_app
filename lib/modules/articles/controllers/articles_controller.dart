import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../models/article_model.dart';

class ArticlesController extends GetxController {
  int selectedCategoryIndex = 0;
  String searchQuery = '';
  bool isLoading = false;

  List<String> categories = ['All'];
  List<String> _categoryIds = [''];
  List<ArticleModel> articles = [];

  @override
  void onInit() {
    super.onInit();
    fetchCategoriesAndArticles();
  }

  Future<void> fetchCategoriesAndArticles() async {
    isLoading = true;
    update();

    final results = await Future.wait([
      ApiClient.get(ApiEndpoints.articleCategories),
      ApiClient.get(ApiEndpoints.articles, query: {'page': 1, 'limit': 20}),
    ]);

    if (results[0].success && results[0].data is List) {
      final cats = (results[0].data as List).whereType<Map<String, dynamic>>().toList();
      categories = ['All', ...cats.map((e) => e['name'] as String? ?? '').where((s) => s.isNotEmpty)];
      _categoryIds = ['', ...cats.map((e) => e['id'] as String? ?? '')];
    }

    if (results[1].success && results[1].data is List) {
      articles = (results[1].data as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => ArticleModel.fromJson(e, fallbackAsset: AppAssets.articleThumb))
          .toList();
    }

    isLoading = false;
    update();
  }

  List<ArticleModel> filtered({bool savedOnly = false}) {
    var list = savedOnly ? articles.where((a) => a.isSaved).toList() : articles;
    final q = searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((a) => a.title.toLowerCase().contains(q)).toList();
    }
    return list;
  }

  Future<void> selectCategory(int index) async {
    selectedCategoryIndex = index;
    isLoading = true;
    update();

    final catId = index < _categoryIds.length ? _categoryIds[index] : '';
    final res = await ApiClient.get(
      ApiEndpoints.articles,
      query: {
        'page': 1,
        'limit': 20,
        if (catId.isNotEmpty) 'category': catId,
      },
    );

    isLoading = false;
    if (res.success && res.data is List) {
      articles = (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => ArticleModel.fromJson(e, fallbackAsset: AppAssets.articleThumb))
          .toList();
    }
    update();
  }

  void updateSearch(String value) {
    searchQuery = value;
    update();
  }

  Future<void> toggleBookmark(ArticleModel article) async {
    final idx = articles.indexWhere((e) => e.id == article.id);
    if (idx == -1) return;

    final res = await ApiClient.post(ApiEndpoints.articleSave(article.id));
    if (res.success) {
      final data = res.data as Map<String, dynamic>?;
      final nextSaved = data?['isSaved'] as bool? ?? !articles[idx].isSaved;
      articles[idx] = articles[idx].copyWith(isSaved: nextSaved);
      update();
      AppSnackbar.showSuccess(
        title: nextSaved ? 'Saved' : 'Removed',
        message: nextSaved ? 'Article saved to bookmarks.' : 'Removed from saved articles.',
      );
    }
  }

  Future<void> openDetails(ArticleModel article) async {
    if (article.id.isNotEmpty) {
      final res = await ApiClient.get(ApiEndpoints.articleDetail(article.id));
      if (res.statusCode == 402 || res.code == 'PREMIUM_REQUIRED') {
        AppSnackbar.showError(
          title: 'Premium Article',
          message: 'Upgrade to Premium to read this article.',
        );
        return;
      }
      if (res.success && res.data is Map<String, dynamic>) {
        final full = ArticleModel.fromJson(
          res.data as Map<String, dynamic>,
          fallbackAsset: article.imageAsset,
        );
        Get.toNamed(AppRoutes.articleDetails, arguments: full);
        return;
      }
    }
    Get.toNamed(AppRoutes.articleDetails, arguments: article);
  }
}
