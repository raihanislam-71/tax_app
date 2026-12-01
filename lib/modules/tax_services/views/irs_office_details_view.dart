import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/tax_services_controller.dart';
import '../models/tax_services_models.dart';
import '../widgets/tax_services_widgets.dart';

class IrsOfficeDetailsView extends StatelessWidget {
  const IrsOfficeDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaxServicesController>(
      builder: (controller) {
        final fallback = controller.nearbyOffices.isNotEmpty
            ? controller.nearbyOffices.first
            : const IrsOfficeModel(
                name: 'IRS Taxpayer Assistance Center',
                address: '300 N Los Angeles St, Los Angeles, CA',
                distance: '',
                imageAsset: AppAssets.irsOffice1,
                phone: '1-800-829-1040',
                hours: 'Mon–Fri, 8:30 AM – 4:30 PM',
              );
        final office = controller.selectedOfficeDetail ??
            (Get.arguments is IrsOfficeModel
                ? Get.arguments as IrsOfficeModel
                : fallback);
        final services = office.services;

        return Scaffold(
          backgroundColor: AppColors.white,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    SizedBox(
                      height: 270,
                      width: double.infinity,
                      child: office.imageUrl.isNotEmpty
                          ? Image.network(
                              office.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  Image.asset(office.imageAsset, fit: BoxFit.cover),
                            )
                          : Image.asset(office.imageAsset, fit: BoxFit.cover),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.2),
                              Colors.black.withValues(alpha: 0.65),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 44,
                      left: 16,
                      child: InkWell(
                        onTap: () => Get.back(),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.35),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.chevron_left, color: AppColors.white),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 24,
                      child: Text(
                        office.name,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.white),
                      ),
                    ),
                  ],
                ),
                Transform.translate(
                  offset: const Offset(0, -18),
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(office.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink)),
                        const SizedBox(height: 16),
                        InkWell(
                          onTap: () => controller.openDirections(office),
                          child: _detailRow(Icons.location_on_outlined, office.address),
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: () => controller.callPhone(office.phone),
                          child: _detailRow(Icons.phone_outlined, office.phone),
                        ),
                        const SizedBox(height: 12),
                        _detailRow(Icons.access_time, office.hours),
                        const SizedBox(height: 22),
                        const Text('Available Services', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink)),
                        const SizedBox(height: 12),
                        for (final s in services) ...[
                          Row(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(color: Color(0xFFE6F6FA), shape: BoxShape.circle),
                                child: const Icon(Icons.check, size: 13, color: AppColors.cyan),
                              ),
                              const SizedBox(width: 10),
                              Expanded(child: Text(s, style: const TextStyle(fontSize: 13.5, color: AppColors.grey))),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                        const SizedBox(height: 14),
                        TaxServiceActionButtons(
                          primaryLabel: 'Contact IRS',
                          primaryIcon: Icons.phone_outlined,
                          onPrimaryTap: () => controller.callPhone(office.phone),
                          secondaryLabel: 'Visit Official Website',
                          secondaryIcon: Icons.language,
                          showExternalIcon: true,
                          onSecondaryTap: () => controller.openExternalUrl(controller.irsInfo.website),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.cyan),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13.5, color: AppColors.ink))),
      ],
    );
  }
}
