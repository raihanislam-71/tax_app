import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/tax_services_controller.dart';
import '../models/tax_services_models.dart';

class NearbyIrsOfficesView extends StatefulWidget {
  const NearbyIrsOfficesView({super.key});

  @override
  State<NearbyIrsOfficesView> createState() => _NearbyIrsOfficesViewState();
}

class _NearbyIrsOfficesViewState extends State<NearbyIrsOfficesView> {
  final MapController _mapController = MapController();
  bool _mapExpanded = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = Get.find<TaxServicesController>();
      if (!controller.hasActiveOfficeFilter && controller.userLat == null) {
        controller.fetchLiveLocationAndOffices();
      }
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _focusOffice(IrsOfficeModel office, int index) {
    setState(() => _selectedIndex = index);
    _mapController.move(LatLng(office.lat, office.lng), 13.5);
  }

  Future<void> _centerOnUser(TaxServicesController controller) async {
    await controller.fetchLiveLocationAndOffices(resetFilter: true);
    if (controller.userLat != null && controller.userLng != null) {
      _mapController.move(
        LatLng(controller.userLat!, controller.userLng!),
        13.0,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaxServicesController>(
      builder: (controller) {
        final offices = controller.nearbyOffices;
        final hasUserLoc = controller.userLat != null && controller.userLng != null;
        final userPoint = hasUserLoc
            ? LatLng(controller.userLat!, controller.userLng!)
            : null;
        final center = (!controller.hasActiveOfficeFilter && userPoint != null)
            ? userPoint
            : (offices.isNotEmpty
                ? LatLng(offices.first.lat, offices.first.lng)
                : (userPoint ?? const LatLng(34.0522, -118.2437)));

        return Scaffold(
          backgroundColor: AppColors.white,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(Icons.chevron_left, size: 26, color: AppColors.ink),
                      ),
                      const Text(
                        'Nearby IRS Offices',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
                      ),
                      IconButton(
                        onPressed: () async {
                          final summary = offices
                              .map((o) => '${o.name} — ${o.address}')
                              .join('\n');
                          await Clipboard.setData(ClipboardData(text: summary));
                          controller.triggerAction('Share', 'Nearby IRS offices copied to clipboard.');
                        },
                        icon: const Icon(Icons.share_outlined, size: 20, color: AppColors.ink),
                      ),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: _mapExpanded ? 420 : 280,
                  width: double.infinity,
                  child: Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: center,
                          initialZoom: 12.0,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.taxrelief.tax_app',
                          ),
                          if (userPoint != null &&
                              offices.isNotEmpty &&
                              _selectedIndex < offices.length)
                            PolylineLayer(
                              polylines: [
                                Polyline(
                                  points: [
                                    userPoint,
                                    LatLng(
                                      offices[_selectedIndex].lat,
                                      offices[_selectedIndex].lng,
                                    ),
                                  ],
                                  color: AppColors.cyan,
                                  strokeWidth: 3.5,
                                ),
                              ],
                            ),
                          MarkerLayer(
                            markers: [
                              if (userPoint != null)
                                Marker(
                                  point: userPoint,
                                  width: 44,
                                  height: 44,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFF1A73E8).withValues(alpha: 0.22),
                                    ),
                                    child: Center(
                                      child: Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: const Color(0xFF1A73E8),
                                          border: Border.all(color: AppColors.white, width: 3),
                                          boxShadow: const [
                                            BoxShadow(color: Color(0x33000000), blurRadius: 4),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              for (int i = 0; i < offices.length; i++)
                                Marker(
                                  point: LatLng(offices[i].lat, offices[i].lng),
                                  width: 38,
                                  height: 38,
                                  child: GestureDetector(
                                    onTap: () {
                                      _focusOffice(offices[i], i);
                                      controller.openOfficeDetails(offices[i]);
                                    },
                                    child: Tooltip(
                                      message: offices[i].name,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: i == _selectedIndex
                                              ? const Color(0xFFE65100)
                                              : const Color(0xFFEF6C00),
                                          shape: BoxShape.circle,
                                          border: Border.all(color: AppColors.white, width: 2.5),
                                          boxShadow: const [
                                            BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 2)),
                                          ],
                                        ),
                                        child: const Icon(
                                          Icons.account_balance,
                                          size: 18,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: FloatingActionButton.small(
                          heroTag: 'irs_my_location',
                          backgroundColor: AppColors.white,
                          foregroundColor: const Color(0xFF1A73E8),
                          onPressed: () => _centerOnUser(controller),
                          child: const Icon(Icons.my_location, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: controller.isLoadingOffices
                      ? const Center(child: CircularProgressIndicator())
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                          children: [
                            Text(
                              '${offices.length} Result${offices.length == 1 ? '' : 's'} Near You',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
                            ),
                            const SizedBox(height: 12),
                            if (offices.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 24),
                                child: Center(
                                  child: Text(
                                    'No IRS offices found for this area.',
                                    style: TextStyle(fontSize: 13.5, color: AppColors.grey),
                                  ),
                                ),
                              )
                            else
                              for (int i = 0; i < offices.length; i++) ...[
                                _officeCard(
                                  offices[i],
                                  onTap: () => controller.openOfficeDetails(offices[i]),
                                  onPinTap: () => _focusOffice(offices[i], i),
                                ),
                                const SizedBox(height: 10),
                              ],
                            const SizedBox(height: 6),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  setState(() => _mapExpanded = !_mapExpanded);
                                  if (offices.isNotEmpty) {
                                    _focusOffice(offices.first, 0);
                                  }
                                },
                                icon: Icon(
                                  _mapExpanded ? Icons.list_alt_outlined : Icons.map_outlined,
                                  size: 18,
                                  color: AppColors.cyan,
                                ),
                                label: Text(
                                  _mapExpanded ? 'Show List' : 'View on Map',
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.cyan),
                                ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: const Color(0xFFE1F4F7),
                                  side: const BorderSide(color: Color(0xFFBCE6EE)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _officeCard(
    IrsOfficeModel office, {
    required VoidCallback onTap,
    required VoidCallback onPinTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(office.imageAsset, width: 76, height: 68, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(office.name, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.ink)),
                  const SizedBox(height: 4),
                  Text(office.address, style: const TextStyle(fontSize: 11.5, color: AppColors.grey)),
                  if (office.distance.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    InkWell(
                      onTap: onPinTap,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on, size: 13, color: AppColors.cyan),
                          const SizedBox(width: 4),
                          Text(office.distance, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.cyan)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.grey, size: 20),
          ],
        ),
      ),
    );
  }
}
