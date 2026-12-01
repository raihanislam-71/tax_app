import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_background_scaffold.dart';
import '../../../routes/app_routes.dart';
import '../controllers/documents_controller.dart';

class DocumentCategoriesView extends StatelessWidget {
  const DocumentCategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DocumentsController>(
      builder: (controller) {
        final categories = controller.filteredCategories;
        return AppBackgroundScaffold(
          backgroundAsset: AppAssets.homepageBg,
          body: SafeArea(
                child: RefreshIndicator(
                  onRefresh: controller.fetchAll,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            InkWell(
                              onTap: () => Get.back(),
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
                                child: const Icon(Icons.arrow_back, size: 18, color: AppColors.ink),
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Text('Documents', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _chip('My Documents', true, () {}),
                            const SizedBox(width: 10),
                            _chip('IRS Forms', false, () => Get.toNamed(AppRoutes.irsFormsBrowse)),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          onChanged: controller.setCategorySearchQuery,
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'Search your documents...',
                            hintStyle: const TextStyle(fontSize: 13.5, color: AppColors.grey),
                            prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.grey),
                            filled: true,
                            fillColor: AppColors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: BorderSide.none),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (controller.isLoading && categories.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (categories.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: Text('No categories found', style: TextStyle(fontSize: 14, color: AppColors.grey)),
                            ),
                          )
                        else
                          for (final cat in categories) ...[
                            InkWell(
                              onTap: () => Get.toNamed(AppRoutes.categoryPdfs, arguments: cat),
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(18)),
                                child: Row(
                                  children: [
                                    Image.asset(AppAssets.folder3dIcon, width: 38, height: 38, fit: BoxFit.contain),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(cat.name, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.ink)),
                                          if (cat.description.isNotEmpty) ...[
                                            const SizedBox(height: 2),
                                            Text(cat.description, style: const TextStyle(fontSize: 11.5, color: AppColors.grey)),
                                          ],
                                        ],
                                      ),
                                    ),
                                    Text(
                                      cat.count.toString().padLeft(2, '0'),
                                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.cyan),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(Icons.chevron_right, size: 18, color: AppColors.cyan),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                      ],
                    ),
                  ),
                ),
              ),
        );
      },
    );
  }

  Widget _chip(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: active ? AppColors.white : AppColors.ink),
        ),
      ),
    );
  }
}
