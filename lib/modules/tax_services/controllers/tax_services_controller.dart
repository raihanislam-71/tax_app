import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../models/tax_services_models.dart';

class TaxServicesController extends GetxController {
  String stateSearchQuery = '';
  String selectedOfficeState = 'New York';
  bool isLoading = false;
  Map<String, dynamic>? irsInfo;

  final List<String> officeStates = const [
    'New York',
    'California',
    'Texas',
    'Florida',
    'Washington, DC',
  ];

  List<StateAgencyModel> featuredStates = [];
  List<String> allStateNames = [];
  List<IrsOfficeModel> nearbyOffices = [];

  @override
  void onInit() {
    super.onInit();
    fetchTaxServices();
  }

  Future<void> fetchTaxServices() async {
    isLoading = true;
    update();

    final results = await Future.wait([
      ApiClient.get(ApiEndpoints.taxIrs),
      ApiClient.get(ApiEndpoints.taxStates),
      ApiClient.get(
        ApiEndpoints.taxOffices,
        query: {'lat': '34.05', 'lng': '-118.24'},
      ),
    ]);

    if (results[0].success && results[0].data is Map<String, dynamic>) {
      irsInfo = results[0].data as Map<String, dynamic>;
    }
    if (results[1].success && results[1].data is List) {
      final list = (results[1].data as List)
          .whereType<Map<String, dynamic>>()
          .map(StateAgencyModel.fromJson)
          .toList();
      featuredStates = list.take(5).toList();
      allStateNames = list.map((e) => e.name).toList();
    }
    if (results[2].success && results[2].data is List) {
      nearbyOffices = (results[2].data as List)
          .whereType<Map<String, dynamic>>()
          .toList()
          .asMap()
          .entries
          .map((e) => IrsOfficeModel.fromJson(
                e.value,
                fallbackAsset: e.key.isEven
                    ? AppAssets.irsOffice1
                    : AppAssets.irsOffice2,
              ))
          .toList();
    }

    isLoading = false;
    update();
  }

  void updateStateSearch(String value) {
    stateSearchQuery = value;
    update();
  }

  void setSelectedOfficeState(String value) {
    selectedOfficeState = value;
    update();
  }

  void openStateDetails(StateAgencyModel state) {
    Get.toNamed(AppRoutes.stateAgencyDetails, arguments: state);
  }

  void openOfficeDetails(IrsOfficeModel office) {
    Get.toNamed(AppRoutes.irsOfficeDetails, arguments: office);
  }

  void triggerAction(String title, String message) {
    AppSnackbar.showSuccess(title: title, message: message);
  }
}
