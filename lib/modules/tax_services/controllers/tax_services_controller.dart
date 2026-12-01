import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../models/tax_services_models.dart';

part 'tax_services_controller_search.dart';
part 'tax_services_controller_offices.dart';
part 'tax_services_controller_actions.dart';

class TaxServicesController extends GetxController {
  String stateSearchQuery = '';
  String officeStateSearch = '';
  String selectedOfficeLocation = '';
  bool hasActiveOfficeFilter = false;
  bool isLoading = false;
  bool isLoadingStates = false;
  bool isLoadingOffices = false;
  bool isLoadingDetail = false;
  String statesError = '';
  double? userLat;
  double? userLng;

  IrsInfoModel irsInfo = IrsInfoModel.defaultInfo;
  List<StateAgencyModel> allStates = [];
  List<IrsOfficeModel> allOffices = [];
  List<IrsOfficeModel> nearbyOffices = [];
  StateAgencyModel? selectedStateDetail;
  IrsOfficeModel? selectedOfficeDetail;

  @override
  void onInit() {
    super.onInit();
    fetchTaxServices();
  }

  Future<void> fetchTaxServices() async {
    if (isLoading) return;
    isLoading = true;
    update();
    try {
      final results = await Future.wait<ApiResponse>([
        _getSafely(ApiEndpoints.taxIrs),
        _getSafely(ApiEndpoints.taxStates),
        _getSafely(ApiEndpoints.taxOffices),
      ]);
      try {
        _applyStatesResponse(results[1]);
      } catch (_) {}
      try {
        if (results[0].success && results[0].data is Map<String, dynamic>) {
          irsInfo = IrsInfoModel.fromJson(
            results[0].data as Map<String, dynamic>,
          );
        }
      } catch (_) {}
      try {
        final officeItems = _extractList(results[2].data, const [
          'offices',
          'items',
          'results',
          'data',
        ]);
        if (results[2].success && officeItems.isNotEmpty) {
          allOffices = _parseOffices(officeItems);
          if (!hasActiveOfficeFilter) {
            nearbyOffices = List<IrsOfficeModel>.from(allOffices);
          }
          final locations = availableOfficeLocations;
          if (selectedOfficeLocation.isEmpty && locations.isNotEmpty) {
            selectedOfficeLocation = locations.first.key;
          }
        }
      } catch (_) {}
    } catch (_) {
      // Keep UI responsive even if parsing or network fails.
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> fetchStates() async {
    if (isLoadingStates) return;
    isLoadingStates = true;
    statesError = '';
    update();
    try {
      final response = await _getSafely(ApiEndpoints.taxStates);
      _applyStatesResponse(response);
    } catch (_) {
      statesError = 'Unable to load states. Please try again.';
    } finally {
      isLoadingStates = false;
      update();
    }
  }

  void _applyStatesResponse(ApiResponse response) {
    final stateItems = _extractStateItems(response.data);
    if (response.success && stateItems.isNotEmpty) {
      allStates = _parseStateItems(stateItems);
      statesError = '';
    } else if (!response.success) {
      statesError = response.message.isNotEmpty
          ? response.message
          : 'Unable to load states (${response.statusCode})';
    }
  }

  List<dynamic> _extractStateItems(dynamic raw) {
    if (raw is List) return raw;
    if (raw is! Map) return const [];
    final map = Map<String, dynamic>.from(raw);
    final merged = <dynamic>[];
    final featured = map['featured'];
    if (featured is List) merged.addAll(featured);
    final list = _extractList(map, const [
      'states',
      'all',
      'others',
      'items',
      'agencies',
      'stateAgencies',
      'results',
      'list',
      'rows',
      'records',
      'data',
    ]);
    if (list.isNotEmpty) {
      merged.addAll(list);
      return merged;
    }
    for (final value in map.values) {
      if (value is Map) {
        final nested = _extractStateItems(value);
        if (nested.isNotEmpty) return nested;
      }
    }
    if (map.values.every((v) => v is Map)) {
      return map.entries.map((e) {
        final item = Map<String, dynamic>.from(e.value as Map);
        item.putIfAbsent('code', () => e.key);
        return item;
      }).toList();
    }
    return merged;
  }

  Future<ApiResponse> _getSafely(String path) async {
    try {
      return await ApiClient.get(path);
    } catch (_) {
      return ApiResponse.failure('Request failed');
    }
  }

  List<dynamic> _extractList(dynamic raw, List<String> keys) {
    if (raw is List) return raw;
    if (raw is Map<String, dynamic>) {
      for (final key in keys) {
        final value = raw[key];
        if (value is List) return value;
      }
    }
    return const [];
  }

  List<IrsOfficeModel> _parseOffices(List raw) {
    const assets = [
      AppAssets.irsOfficeHero,
      AppAssets.irsOffice1,
      AppAssets.irsOffice2,
    ];
    return raw
        .whereType<Map<String, dynamic>>()
        .toList()
        .asMap()
        .entries
        .map(
          (entry) => IrsOfficeModel.fromJson(
            entry.value,
            fallbackAsset: assets[entry.key % assets.length],
          ),
        )
        .toList();
  }
}
