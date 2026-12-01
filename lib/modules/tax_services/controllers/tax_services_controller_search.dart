part of 'tax_services_controller.dart';

extension TaxServicesControllerSearch on TaxServicesController {
  List<StateAgencyModel> get featuredStates => allStates.take(5).toList();

  List<StateAgencyModel> get filteredStates {
    final query = stateSearchQuery.trim().toLowerCase();
    if (query.isEmpty) return allStates;
    return allStates
        .where(
          (state) =>
              state.name.toLowerCase().contains(query) ||
              state.abbr.toLowerCase().contains(query) ||
              state.agencyName.toLowerCase().contains(query),
        )
        .toList();
  }

  List<StateAgencyModel> _parseStateItems(List<dynamic> items) {
    final seen = <String>{};
    final states = <StateAgencyModel>[];
    for (final item in items) {
      final model = item is Map
          ? StateAgencyModel.fromJson(Map<String, dynamic>.from(item))
          : StateAgencyModel(
              abbr: StateAgencyModel.stateCodeForName(item?.toString() ?? ''),
              name: item?.toString().trim() ?? '',
              agencyName: '${item?.toString().trim() ?? ''} Tax Agency',
              subtitle: 'State of ${item?.toString().trim() ?? ''} · Income tax',
              phone: '',
              website: '',
              address: '',
              hours: 'Mon–Fri, 8 AM – 5 PM',
            );
      if (model.name.trim().isEmpty) continue;
      final key = '${model.abbr.toLowerCase()}|${model.name.toLowerCase()}';
      if (seen.add(key)) states.add(model);
    }
    states.sort((a, b) => a.name.compareTo(b.name));
    return states;
  }

  List<({String key, String label, String stateCode, String city})>
  get availableOfficeLocations {
    final seen = <String>{};
    final locations =
        <({String key, String label, String stateCode, String city})>[];

    // Nearby results can change after a search, so the selector uses the
    // complete office catalogue and keeps every choice when returning.
    for (final office in allOffices) {
      final city = office.city.trim();
      final state = office.state.trim();
      final label = city.isNotEmpty && state.isNotEmpty
          ? '$city, $state'
          : (city.isNotEmpty ? city : (state.isNotEmpty ? state : office.name));
      final key = label.toLowerCase();
      if (seen.add(key)) {
        locations.add((key: key, label: label, stateCode: state, city: city));
      }
    }

    locations.sort((a, b) => a.label.compareTo(b.label));
    return locations;
  }

  List<({String key, String label, String stateCode, String city})>
  get filteredOfficeLocations {
    final query = officeStateSearch.trim().toLowerCase();
    final locations = availableOfficeLocations;
    if (query.isEmpty) return locations;
    return locations
        .where(
          (location) =>
              location.label.toLowerCase().contains(query) ||
              location.city.toLowerCase().contains(query) ||
              location.stateCode.toLowerCase().contains(query),
        )
        .toList();
  }

  void updateStateSearch(String value) {
    stateSearchQuery = value;
    update();
  }

  void updateOfficeStateSearch(String value) {
    officeStateSearch = value;
    final query = value.trim().toLowerCase();
    if (query.isNotEmpty) {
      final matches = availableOfficeLocations.where(
        (location) =>
            location.label.toLowerCase().contains(query) ||
            location.city.toLowerCase().contains(query) ||
            location.stateCode.toLowerCase().contains(query),
      );
      if (matches.isNotEmpty) {
        selectedOfficeLocation = matches.first.key;
      }
    }
    update();
  }

  void setSelectedOfficeLocation(String key) {
    selectedOfficeLocation = key;
    update();
  }
}
