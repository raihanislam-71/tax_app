import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_background_scaffold.dart';
import '../../../routes/app_routes.dart';
import '../controllers/documents_controller.dart';
import '../models/document_item_model.dart';
import '../widgets/document_more_menu.dart';
import '../widgets/send_fax_banner_card.dart';

class CategoryPdfsView extends StatelessWidget {
  const CategoryPdfsView({super.key});

  @override
  Widget build(BuildContext context) {
    final arg = Get.arguments;
    final DocumentCategoryModel? catModel = arg is DocumentCategoryModel ? arg : null;
    final categoryTitle = catModel?.name ?? (arg is String ? arg : 'Income Documents');
    final categorySubtitle = catModel?.description ?? 'Salary slips, income statements';
    final categoryKey = catModel?.key ?? categoryTitle;

    return GetBuilder<DocumentsController>(
      builder: (controller) {
        final docs = controller.documentsForCategory(categoryKey);
        return AppBackgroundScaffold(
          backgroundAsset: AppAssets.homepageBg,
          body: SafeArea(
                child: RefreshIndicator(
                  onRefresh: controller.fetchAll,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            InkWell(
                              onTap: () => Get.back(),
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                width: 38, height: 38,
                                decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
                                child: const Icon(Icons.arrow_back, size: 18, color: AppColors.ink),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                categoryTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SendFaxBannerCard(
                          title: 'Upload Your Documents',
                          subtitle: 'Securely store your important tax files.',
                          buttonLabel: 'Upload Document',
                          onSendFax: () => controller.openUploadSheet(category: categoryKey),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(18)),
                          child: Row(
                            children: [
                              Image.asset(AppAssets.folder3dIcon, width: 38, height: 38),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(categoryTitle, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.ink)),
                                    if (categorySubtitle.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(categorySubtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.grey)),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          onChanged: controller.setCategoryDocsSearchQuery,
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'Search Category',
                            hintStyle: const TextStyle(fontSize: 13.5, color: AppColors.grey),
                            prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.grey),
                            filled: true,
                            fillColor: AppColors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: BorderSide.none),
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (docs.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 32),
                            child: Text('No documents in this category', style: TextStyle(fontSize: 13.5, color: AppColors.grey)),
                          )
                        else
                          for (final doc in docs) ...[
                            InkWell(
                              onTap: () => Get.toNamed(AppRoutes.previewEdit, arguments: doc),
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                                decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(18)),
                                child: Row(
                                  children: [
                                    Image.asset(AppAssets.pdfIcon, width: 34, height: 34),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(doc.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink)),
                                          const SizedBox(height: 3),
                                          Text(doc.timestamp, style: const TextStyle(fontSize: 11.5, color: AppColors.grey)),
                                        ],
                                      ),
                                    ),
                                    DocumentMoreMenu(doc: doc, controller: controller),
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
}
