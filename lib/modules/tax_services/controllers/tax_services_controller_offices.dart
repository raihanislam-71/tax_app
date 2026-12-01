part of 'tax_services_controller.dart';

extension TaxServicesControllerOffices on TaxServicesController {
  Future<void> findOfficesForSelectedLocation() async {
    hasActiveOfficeFilter = true;
    isLoadingOffices = true;
    final locations = availableOfficeLocations;
    final selected = locations
        .where((location) => location.key == selectedOfficeLocation)
        .firstOrNull;
    final query = officeStateSearch.trim().toLowerCase();

    update();
    Get.toNamed(AppRoutes.nearbyIrsOffices);
    try {
      final response = await ApiClient.get(
        ApiEndpoints.taxOffices,
        query: {
          if (selected != null && selected.stateCode.isNotEmpty)
            'state': selected.stateCode,
        },
      );
      final officeItems = _extractList(response.data, const [
        'offices',
        'items',
        'results',
        'data',
      ]);
      final source = response.success && officeItems.isNotEmpty
          ? _parseOffices(officeItems)
          : allOffices;

      if (selected != null) {
        nearbyOffices = source.where((office) {
          final cityMatch =
              selected.city.isNotEmpty &&
              (office.city.toLowerCase() == selected.city.toLowerCase() ||
                  office.address.toLowerCase().contains(
                    selected.city.toLowerCase(),
                  ) ||
                  office.name.toLowerCase().contains(
                    selected.city.toLowerCase(),
                  ));
          final stateMatch =
              selected.stateCode.isNotEmpty &&
              office.state.toLowerCase() == selected.stateCode.toLowerCase();
          return cityMatch || (selected.city.isEmpty && stateMatch);
        }).toList();
      } else if (query.isNotEmpty) {
        nearbyOffices = source
            .where(
              (office) =>
                  office.name.toLowerCase().contains(query) ||
                  office.address.toLowerCase().contains(query) ||
                  office.city.toLowerCase().contains(query) ||
                  office.state.toLowerCase().contains(query),
            )
            .toList();
      } else {
        nearbyOffices = List<IrsOfficeModel>.from(source);
      }
    } catch (_) {
      // Keep the last available office results when the request fails.
    } finally {
      isLoadingOffices = false;
      update();
    }
  }

  Future<void> openOfficeDetails(IrsOfficeModel office) async {
    selectedOfficeDetail = office;
    isLoadingDetail = true;
    update();
    Get.toNamed(AppRoutes.irsOfficeDetails, arguments: office);
    if (office.id.isNotEmpty) {
      final response = await ApiClient.get(
        ApiEndpoints.taxOfficeDetail(office.id),
      );
      if (response.success && response.data is Map<String, dynamic>) {
        selectedOfficeDetail = IrsOfficeModel.fromJson(
          response.data as Map<String, dynamic>,
          fallbackAsset: office.imageAsset,
        );
      }
    }
    isLoadingDetail = false;
    update();
  }

  Future<void> fetchLiveLocationAndOffices({bool resetFilter = false}) async {
    if (resetFilter) hasActiveOfficeFilter = false;
    isLoadingOffices = true;
    update();
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (enabled) {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always) {
          final position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 6),
            ),
          );
          userLat = position.latitude;
          userLng = position.longitude;
        }
      }
      if (userLat != null && userLng != null && !hasActiveOfficeFilter) {
        final response = await ApiClient.get(
          ApiEndpoints.taxOffices,
          query: {'lat': userLat.toString(), 'lng': userLng.toString()},
        );
        final officeItems = _extractList(response.data, const [
          'offices',
          'items',
          'results',
          'data',
        ]);
        if (response.success && officeItems.isNotEmpty) {
          nearbyOffices = _parseOffices(officeItems);
        }
      }
    } catch (_) {
      // Location unavailable or denied; keep the current office list.
    } finally {
      isLoadingOffices = false;
      update();
    }
  }
}
