import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_background_scaffold.dart';
import '../controllers/tax_services_controller.dart';
import '../widgets/tax_services_widgets.dart';

class FindIrsOfficesView extends StatelessWidget {
  const FindIrsOfficesView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaxServicesController>(
      initState: (_) {
        final c = Get.find<TaxServicesController>();
        if (c.allOffices.isEmpty && !c.isLoading) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => c.fetchTaxServices(),
          );
        }
      },
      builder: (controller) {
        final locations = controller.availableOfficeLocations;
        final selectedKey =
            locations.any((l) => l.key == controller.selectedOfficeLocation)
            ? controller.selectedOfficeLocation
            : (locations.isNotEmpty ? locations.first.key : null);
        return AppBackgroundScaffold(
          backgroundAsset: AppAssets.homepageBg,
          body: SafeArea(
                child: RefreshIndicator(
                  onRefresh: controller.fetchTaxServices,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TaxServiceHeader(title: 'Find IRS Offices'),
                        const SizedBox(height: 20),
                        const Text(
                          'Find Nearby IRS Offices',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Select your state to locate nearby IRS Taxpayer Assistance Centers.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.grey,
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          onChanged: controller.updateOfficeStateSearch,
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'Search city or state (e.g. New York, Boston)...',
                            hintStyle: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.lightGrey,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              size: 18,
                              color: AppColors.grey,
                            ),
                            filled: true,
                            fillColor: AppColors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (controller.isLoading && locations.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else
                          DropdownButtonFormField<String>(
                            key: ValueKey(selectedKey),
                            initialValue: selectedKey,
                            isExpanded: true,
                            items: locations
                                .map(
                                  (l) => DropdownMenuItem(
                                    value: l.key,
                                    child: Text(
                                      l.label,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                controller.setSelectedOfficeLocation(v);
                              }
                            },
                            decoration: InputDecoration(
                              isDense: true,
                              filled: true,
                              fillColor: AppColors.white,
                              hintText: locations.isEmpty
                                  ? 'Pull down to retry loading locations'
                                  : 'Select location',
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        if (locations.isEmpty && !controller.isLoading) ...[
                          const SizedBox(height: 8),
                          const Text(
                            'Locations could not be loaded. Pull down to try again.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: locations.isEmpty || controller.isLoading
                                ? null
                                : controller.findOfficesForSelectedLocation,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            child: const Text(
                              'Find Offices',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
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
