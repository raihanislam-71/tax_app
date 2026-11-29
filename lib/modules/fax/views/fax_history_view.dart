import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../controllers/fax_controller.dart';
import '../models/fax_models.dart';

class FaxHistoryView extends StatelessWidget {
  const FaxHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FaxController>(
      builder: (controller) {
        final items = controller.filteredHistory;
        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(AppAssets.homepageBg, fit: BoxFit.cover),
              ),
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(controller),
                    if (controller.isSearchingHistory) _searchBar(controller),
                    _filterRow(controller),
                    const SizedBox(height: 16),
                    Expanded(
                      child: items.isEmpty
                          ? const Center(
                              child: Text(
                                'No fax history found',
                                style: TextStyle(fontSize: 14, color: AppColors.grey, fontWeight: FontWeight.w500),
                              ),
                            )
                          : ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                              itemCount: items.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 12),
                              itemBuilder: (_, index) => _historyCard(items[index]),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _header(FaxController controller) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Row(
          children: [
            InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(Icons.arrow_back, size: 19, color: AppColors.ink),
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Text(
                'Fax History',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.ink),
              ),
            ),
            IconButton(
              onPressed: controller.toggleHistorySearch,
              icon: Icon(
                controller.isSearchingHistory ? Icons.close_rounded : Icons.search_rounded,
                size: 23,
                color: AppColors.ink,
              ),
              splashRadius: 22,
            ),
          ],
        ),
      );

  Widget _searchBar(FaxController controller) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: TextField(
          onChanged: controller.setHistorySearchQuery,
          style: const TextStyle(fontSize: 14, color: AppColors.ink),
          decoration: InputDecoration(
            hintText: 'Search by document or recipient...',
            hintStyle: const TextStyle(fontSize: 13.5, color: AppColors.lightGrey),
            prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.grey),
            filled: true,
            fillColor: AppColors.white.withValues(alpha: 0.9),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
      );

  Widget _filterRow(FaxController controller) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            for (int i = 0; i < controller.historyFilters.length; i++) ...[
              GestureDetector(
                onTap: () => controller.selectHistoryFilter(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  decoration: BoxDecoration(
                    color: i == controller.historyFilterIndex
                        ? AppColors.ink
                        : AppColors.white.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    controller.historyFilterLabel(i),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: i == controller.historyFilterIndex ? AppColors.white : const Color(0xFF4B5563),
                    ),
                  ),
                ),
              ),
              if (i < controller.historyFilters.length - 1) const SizedBox(width: 8),
            ],
          ],
        ),
      );

  Widget _historyCard(FaxHistoryItem item) {
    final (circleBg, iconColor, iconData, pillBg, pillFg, pillLabel) = switch (item.status) {
      FaxStatus.delivered => (
          const Color(0xFF10B981),
          AppColors.white,
          Icons.check_rounded,
          const Color(0xFFDFF5EA),
          const Color(0xFF059669),
          'Delivered',
        ),
      FaxStatus.sending => (
          const Color(0xFFE5EDF5),
          AppColors.ink,
          Icons.send_rounded,
          const Color(0xFFE9EFF5),
          AppColors.ink,
          'Sending',
        ),
      FaxStatus.failed => (
          const Color(0xFFF43F5E),
          AppColors.white,
          Icons.close_rounded,
          const Color(0xFFFDE2E7),
          const Color(0xFFE11D48),
          'Failed',
        ),
    };

    return InkWell(
      onTap: () => Get.toNamed(
        item.status == FaxStatus.failed ? AppRoutes.faxFailed : AppRoutes.faxDetails,
        arguments: item,
      ),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: circleBg, shape: BoxShape.circle),
              child: Icon(iconData, size: item.status == FaxStatus.sending ? 19 : 22, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'To: ${item.recipient}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.timeAgo,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(color: pillBg, borderRadius: BorderRadius.circular(999)),
              child: Text(pillLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: pillFg)),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, size: 20, color: Color(0xFF6B7280)),
          ],
        ),
      ),
    );
  }
}
