import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_background_scaffold.dart';
import '../controllers/tax_services_controller.dart';
import '../widgets/tax_services_widgets.dart';

class IrsHelplinesView extends StatelessWidget {
  const IrsHelplinesView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaxServicesController>(
      builder: (controller) {
        final info = controller.irsInfo;
        final helplines = info.helplines;
        return AppBackgroundScaffold(
          backgroundAsset: AppAssets.homepageBg,
          body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const TaxServiceHeader(title: 'IRS Services'),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0C2340), Color(0xFF1570EF)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Internal Revenue Service',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.white),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Federal tax help for individuals',
                              style: TextStyle(fontSize: 13, color: Color(0xFFD6E8FF)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(18)),
                        child: Column(
                          children: [
                            for (int i = 0; i < helplines.length; i++) ...[
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(helplines[i].label, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                                          const SizedBox(height: 2),
                                          Text(helplines[i].phone, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.ink)),
                                          const SizedBox(height: 2),
                                          Text(helplines[i].hours, style: const TextStyle(fontSize: 11.5, color: AppColors.lightGrey)),
                                        ],
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () => controller.callPhone(helplines[i].phone),
                                      borderRadius: BorderRadius.circular(999),
                                      child: Container(
                                        width: 40,
                                        height: 40,
                                        decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                        child: const Icon(Icons.phone_outlined, color: AppColors.white, size: 17),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (i < helplines.length - 1) const Divider(height: 1, color: AppColors.border),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      TaxServiceActionButtons(
                        primaryLabel: 'Call IRS',
                        primaryIcon: Icons.phone_outlined,
                        onPrimaryTap: () => controller.callPhone(info.phone),
                        secondaryLabel: 'Visit IRS.gov',
                        secondaryIcon: Icons.language,
                        onSecondaryTap: () => controller.openExternalUrl(info.website),
                      ),
                    ],
                  ),
                ),
              ),
        );
      },
    );
  }
}
