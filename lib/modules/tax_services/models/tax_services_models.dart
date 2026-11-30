class StateAgencyModel {
  const StateAgencyModel({
    required this.abbr,
    required this.name,
    required this.agencyName,
    required this.subtitle,
    required this.phone,
    required this.website,
    required this.address,
    required this.hours,
  });

  final String abbr;
  final String name;
  final String agencyName;
  final String subtitle;
  final String phone;
  final String website;
  final String address;
  final String hours;

  factory StateAgencyModel.fromJson(Map<String, dynamic> json) {
    final abbr = json['code'] as String? ?? json['abbr'] as String? ?? '';
    final name = json['name'] as String? ?? '';
    return StateAgencyModel(
      abbr: abbr,
      name: name,
      agencyName: json['agencyName'] as String? ?? '$name Tax Agency',
      subtitle: json['subtitle'] as String? ?? 'State of $name · Income tax',
      phone: json['phone'] as String? ?? '',
      website: json['website'] as String? ?? '',
      address: json['address'] as String? ?? '',
      hours: json['hours'] as String? ?? 'Mon–Fri, 8 AM – 5 PM',
    );
  }
}

class IrsOfficeModel {
  const IrsOfficeModel({
    this.id = '',
    required this.name,
    required this.address,
    required this.distance,
    required this.imageAsset,
    required this.phone,
    required this.hours,
  });

  final String id;
  final String name;
  final String address;
  final String distance;
  final String imageAsset;
  final String phone;
  final String hours;

  factory IrsOfficeModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackAsset,
  }) {
    final dist = json['distanceMi'];
    return IrsOfficeModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'IRS Office',
      address: json['address'] as String? ?? '',
      distance: dist != null ? '${(dist as num).toStringAsFixed(1)} mi' : '',
      imageAsset: fallbackAsset,
      phone: json['phone'] as String? ?? '1-800-829-1040',
      hours: json['hours'] as String? ?? 'Mon–Fri, 8:30 AM – 4:30 PM',
    );
  }
}
