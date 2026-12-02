part of 'tax_services_controller.dart';

extension TaxServicesControllerActions on TaxServicesController {
  Future<void> openStateDetails(StateAgencyModel state) async {
    selectedStateDetail = state;
    isLoadingDetail = true;
    update();
    Get.toNamed(AppRoutes.stateAgencyDetails, arguments: state);
    if (state.abbr.isNotEmpty) {
      final response = await ApiClient.get(
        ApiEndpoints.taxStateDetail(state.abbr),
      );
      if (response.success && response.data is Map<String, dynamic>) {
        selectedStateDetail = StateAgencyModel.fromJson(
          response.data as Map<String, dynamic>,
        );
      }
    }
    isLoadingDetail = false;
    update();
  }

  Future<void> openDirections(IrsOfficeModel office) async {
    final destination = '${office.lat},${office.lng}';
    final origin = (userLat != null && userLng != null)
        ? '&origin=$userLat,$userLng'
        : '';
    await openExternalUrl(
      'https://www.google.com/maps/dir/?api=1$origin&destination=$destination',
    );
  }

  Future<void> openExternalUrl(String rawUrl) async {
    final normalized =
        rawUrl.startsWith('http://') || rawUrl.startsWith('https://')
        ? rawUrl
        : 'https://$rawUrl';
    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        !(await launchUrl(uri, mode: LaunchMode.externalApplication))) {
      AppSnackbar.showError(title: 'Link', message: 'Could not open $rawUrl');
    }
  }

  Future<void> callPhone(String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri(scheme: 'tel', path: clean);
    if (!(await launchUrl(uri))) {
      AppSnackbar.showInfo(title: 'Phone', message: 'Call $phone');
    }
  }

  void triggerAction(String title, String message) {
    AppSnackbar.showInfo(title: title, message: message);
  }
}
