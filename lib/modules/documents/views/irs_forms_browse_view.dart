import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_background_scaffold.dart';
import '../../../routes/app_routes.dart';
import '../controllers/documents_controller.dart';
import '../models/document_item_model.dart';

class IrsFormsBrowseView extends StatelessWidget {
  const IrsFormsBrowseView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DocumentsController>(
      builder: (controller) {
        final categories = controller.irsCategories;
        final forms = controller.filteredIrsForms;
        return AppBackgroundScaffold(
          backgroundAsset: AppAssets.homepageBg,
          body: SafeArea(
                child: RefreshIndicator(
                  onRefresh: controller.fetchIrsForms,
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
                              decoration: const BoxDecoration(
                                  color: AppColors.white,
                                  shape: BoxShape.circle),
                              child: const Icon(Icons.arrow_back,
                                  size: 18, color: AppColors.ink),
                            ),
                          ),
                          const SizedBox(width: 14),
                          const Text('IRS Forms',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        onChanged: controller.setIrsSearchQuery,
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'Search by name or form number',
                          hintStyle: const TextStyle(
                              fontSize: 13.5, color: AppColors.grey),
                          prefixIcon: const Icon(Icons.search,
                              size: 18, color: AppColors.grey),
                          filled: true,
                          fillColor: AppColors.white,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(999),
                              borderSide: BorderSide.none),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (int i = 0; i < categories.length; i++) ...[
                              GestureDetector(
                                onTap: () => controller.selectIrsCategory(i),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: i == controller.selectedIrsCategoryIndex
                                        ? AppColors.primary
                                        : AppColors.white,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    categories[i],
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          i == controller.selectedIrsCategoryIndex
                                              ? AppColors.white
                                              : AppColors.ink,
                                    ),
                                  ),
                                ),
                              ),
                              if (i < categories.length - 1)
                                const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (controller.isLoading && forms.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (forms.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(
                            child: Text(
                              'No matching IRS forms found',
                              style: TextStyle(
                                  fontSize: 14, color: AppColors.grey),
                            ),
                          ),
                        )
                      else
                        for (final form in forms) ...[
                          _formCard(controller, form),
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

  Widget _formCard(DocumentsController controller, DocumentItemModel form) {
    final badge = form.title.split(' ').take(2).join('\n');
    final isDownloading = controller.downloadingFormId == form.id;
    return InkWell(
      onTap: () => Get.toNamed(AppRoutes.irsFormDetails, arguments: form),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: AppColors.white, borderRadius: BorderRadius.circular(18)),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: const Color(0xFFFEF0F0),
                  borderRadius: BorderRadius.circular(12)),
              child: Center(
                child: Text(badge,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.error)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(form.title,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink)),
                  const SizedBox(height: 2),
                  Text(form.timestamp,
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.grey)),
                ],
              ),
            ),
            InkWell(
              onTap: isDownloading ? null : () => controller.downloadIrsForm(form),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Color(0xFFE6F6FA),
                  shape: BoxShape.circle,
                ),
                child: isDownloading
                    ? const Padding(
                        padding: EdgeInsets.all(8),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.download_outlined,
                        size: 17,
                        color: AppColors.cyan,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
