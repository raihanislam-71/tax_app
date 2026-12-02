class IrsHelplineModel {
  const IrsHelplineModel({
    required this.label,
    required this.phone,
    required this.hours,
  });

  final String label;
  final String phone;
  final String hours;

  factory IrsHelplineModel.fromJson(Map<String, dynamic> json) {
    return IrsHelplineModel(
      label: (json['label'] ?? json['name'] ?? json['title'] ?? 'Helpline').toString(),
      phone: (json['phone'] ?? json['number'] ?? '800-829-1040').toString(),
      hours: (json['hours'] ?? 'Mon–Fri, 7 AM – 7 PM local time').toString(),
    );
  }
}

class IrsPaymentServiceModel {
  const IrsPaymentServiceModel({required this.title, required this.url});

  final String title;
  final String url;

  factory IrsPaymentServiceModel.fromJson(dynamic raw) {
    if (raw is String) {
      return IrsPaymentServiceModel(title: raw, url: 'https://www.irs.gov/payments');
    }
    if (raw is Map<String, dynamic>) {
      return IrsPaymentServiceModel(
        title: (raw['title'] ?? raw['name'] ?? raw['label'] ?? 'IRS Service').toString(),
        url: (raw['url'] ?? raw['website'] ?? 'https://www.irs.gov/payments').toString(),
      );
    }
    return const IrsPaymentServiceModel(title: 'IRS Service', url: 'https://www.irs.gov/payments');
  }
}

class IrsInfoModel {
  const IrsInfoModel({
    required this.phone,
    required this.hours,
    required this.website,
    required this.paymentPortalUrl,
    required this.idmeCreateUrl,
    required this.idmeSignInUrl,
    required this.idmeHelpUrl,
    required this.helplines,
    required this.paymentServices,
  });

  final String phone;
  final String hours;
  final String website;
  final String paymentPortalUrl;
  final String idmeCreateUrl;
  final String idmeSignInUrl;
  final String idmeHelpUrl;
  final List<IrsHelplineModel> helplines;
  final List<IrsPaymentServiceModel> paymentServices;

  factory IrsInfoModel.fromJson(Map<String, dynamic> json) {
    final rawHelplines = (json['helplines'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(IrsHelplineModel.fromJson)
        .toList();
    final rawServices = (json['paymentServices'] ?? json['services'] ?? []) is List
        ? ((json['paymentServices'] ?? json['services']) as List)
            .map(IrsPaymentServiceModel.fromJson)
            .toList()
        : <IrsPaymentServiceModel>[];
    final idme = json['idme'] is Map<String, dynamic> ? json['idme'] as Map<String, dynamic> : json;

    return IrsInfoModel(
      phone: (json['phone'] ?? (rawHelplines.isNotEmpty ? rawHelplines.first.phone : '1-800-829-1040')).toString(),
      hours: (json['hours'] ?? (rawHelplines.isNotEmpty ? rawHelplines.first.hours : 'Mon – Fri, 7 AM – 7 PM (Local Time)')).toString(),
      website: (json['website'] ?? json['url'] ?? 'https://www.irs.gov').toString(),
      paymentPortalUrl: (json['paymentPortalUrl'] ?? json['paymentsUrl'] ?? 'https://www.irs.gov/payments').toString(),
      idmeCreateUrl: (idme['createUrl'] ?? idme['signupUrl'] ?? 'https://sa.www4.irs.gov/ola/').toString(),
      idmeSignInUrl: (idme['signInUrl'] ?? idme['loginUrl'] ?? 'https://api.id.me/en/session/new').toString(),
      idmeHelpUrl: (idme['helpUrl'] ?? idme['learnMoreUrl'] ?? 'https://help.id.me/').toString(),
      helplines: rawHelplines.isNotEmpty ? rawHelplines : defaultInfo.helplines,
      paymentServices: rawServices.isNotEmpty ? rawServices : defaultInfo.paymentServices,
    );
  }

  static const IrsInfoModel defaultInfo = IrsInfoModel(
    phone: '1-800-829-1040',
    hours: 'Mon – Fri, 7 AM – 7 PM (Local Time)',
    website: 'https://www.irs.gov',
    paymentPortalUrl: 'https://www.irs.gov/payments',
    idmeCreateUrl: 'https://sa.www4.irs.gov/ola/',
    idmeSignInUrl: 'https://api.id.me/en/session/new',
    idmeHelpUrl: 'https://help.id.me/',
    helplines: [
      IrsHelplineModel(label: 'Individuals', phone: '800-829-1040', hours: 'Mon-Fri, 7 AM - 7 PM local time'),
      IrsHelplineModel(label: 'Businesses', phone: '800-829-4933', hours: 'Mon-Fri, 7 AM - 7 PM local time'),
      IrsHelplineModel(label: 'Refund hotline', phone: '800-829-1954', hours: '24/7 automated'),
    ],
    paymentServices: [
      IrsPaymentServiceModel(title: 'Pay Taxes', url: 'https://www.irs.gov/payments/direct-pay'),
      IrsPaymentServiceModel(title: 'Payment Plan', url: 'https://www.irs.gov/payments/online-payment-agreement-application'),
      IrsPaymentServiceModel(title: 'Check Payment Status', url: 'https://www.irs.gov/payments/view-your-tax-account'),
      IrsPaymentServiceModel(title: 'View Payment Options', url: 'https://www.irs.gov/payments'),
    ],
  );
}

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
    final map = json['state'] is Map
        ? Map<String, dynamic>.from(json['state'] as Map)
        : json;
    final rawAgency = map['agency'] ?? map['taxAgency'] ?? map['tax_agency'];
    final agencyMap = rawAgency is Map
        ? Map<String, dynamic>.from(rawAgency)
        : const <String, dynamic>{};

    final name = _pickText(map, const [
      'name',
      'stateName',
      'state_name',
      'state',
      'label',
    ]);
    final rawAbbr = _pickText(map, const [
      'code',
      'abbr',
      'stateCode',
      'state_code',
      'stateAbbr',
      'state_abbr',
      'abbreviation',
      'postalCode',
    ]);
    final abbr = rawAbbr.isNotEmpty ? rawAbbr : stateCodeForName(name);
    final agency = _pickFromMaps(
      [map, agencyMap],
      const ['agencyName', 'agency_name', 'agency', 'taxAgency', 'tax_agency'],
      fallbackMapKeys: const ['name', 'title'],
      secondaryMap: agencyMap,
    );
    final subtitle = _pickFromMaps([agencyMap, map], const [
      'subtitle',
      'taxType',
      'tax_type',
      'description',
    ]);
    final phone = _pickFromMaps([agencyMap, map], const [
      'phone',
      'phoneNumber',
      'phone_number',
    ]);
    final website = _pickFromMaps([agencyMap, map], const [
      'website',
      'websiteUrl',
      'website_url',
      'url',
    ]);
    final address = _pickFromMaps([agencyMap, map], const [
      'address',
      'officeAddress',
      'mailingAddress',
    ]);
    final hours = _pickFromMaps([agencyMap, map], const [
      'hours',
      'officeHours',
      'workingHours',
    ]);

    return StateAgencyModel(
      abbr: abbr,
      name: name,
      agencyName: agency.isNotEmpty ? agency : '$name Tax Agency',
      subtitle: subtitle.isNotEmpty
          ? subtitle
          : 'State of $name · Income tax',
      phone: phone,
      website: website,
      address: address,
      hours: hours.isNotEmpty ? hours : 'Mon–Fri, 8 AM – 5 PM',
    );
  }

  static String _pickFromMaps(
    List<Map<String, dynamic>> maps,
    List<String> keys, {
    List<String> fallbackMapKeys = const [],
    Map<String, dynamic> secondaryMap = const {},
  }) {
    if (secondaryMap.isNotEmpty && fallbackMapKeys.isNotEmpty) {
      final fromAgency = _pickText(secondaryMap, fallbackMapKeys);
      if (fromAgency.isNotEmpty) return fromAgency;
    }
    for (final m in maps) {
      final value = _pickText(m, keys);
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  static String _pickText(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final raw = map[key];
      if (raw == null || raw is Map || raw is List) continue;
      final value = raw.toString().trim();
      if (value.isNotEmpty && value != 'null') return value;
    }
    return '';
  }

  static String stateCodeForName(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return '';
    const codes = {
      'alabama': 'AL', 'alaska': 'AK', 'arizona': 'AZ', 'arkansas': 'AR',
      'california': 'CA', 'colorado': 'CO', 'connecticut': 'CT',
      'delaware': 'DE', 'district of columbia': 'DC', 'florida': 'FL',
      'georgia': 'GA', 'hawaii': 'HI', 'idaho': 'ID', 'illinois': 'IL',
      'indiana': 'IN', 'iowa': 'IA', 'kansas': 'KS', 'kentucky': 'KY',
      'louisiana': 'LA', 'maine': 'ME', 'maryland': 'MD',
      'massachusetts': 'MA', 'michigan': 'MI', 'minnesota': 'MN',
      'mississippi': 'MS', 'missouri': 'MO', 'montana': 'MT',
      'nebraska': 'NE', 'nevada': 'NV', 'new hampshire': 'NH',
      'new jersey': 'NJ', 'new mexico': 'NM', 'new york': 'NY',
      'north carolina': 'NC', 'north dakota': 'ND', 'ohio': 'OH',
      'oklahoma': 'OK', 'oregon': 'OR', 'pennsylvania': 'PA',
      'rhode island': 'RI', 'south carolina': 'SC', 'south dakota': 'SD',
      'tennessee': 'TN', 'texas': 'TX', 'utah': 'UT', 'vermont': 'VT',
      'virginia': 'VA', 'washington': 'WA', 'west virginia': 'WV',
      'wisconsin': 'WI', 'wyoming': 'WY',
    };
    return codes[clean.toLowerCase()] ??
        (clean.length >= 2 ? clean.substring(0, 2).toUpperCase() : clean);
  }
}

class IrsOfficeModel {
  const IrsOfficeModel({
    this.id = '',
    required this.name,
    required this.address,
    required this.distance,
    required this.imageAsset,
    this.imageUrl = '',
    required this.phone,
    required this.hours,
    this.lat = 34.0522,
    this.lng = -118.2437,
    this.state = '',
    this.city = '',
    this.services = const [
      'Tax return assistance',
      'Payment help',
      'Account services',
    ],
  });

  final String id;
  final String name;
  final String address;
  final String distance;
  final String imageAsset;
  final String imageUrl;
  final String phone;
  final String hours;
  final double lat;
  final double lng;
  final String state;
  final String city;
  final List<String> services;

  factory IrsOfficeModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackAsset,
  }) {
    final dist = _toDouble(json['distanceMi'] ?? json['distance']);
    final lat = _toDouble(json['lat'] ?? json['latitude']) ?? 34.0522;
    final lng =
        _toDouble(json['lng'] ?? json['lon'] ?? json['longitude']) ?? -118.2437;
    final rawServices = json['services'];
    final parsedServices = rawServices is List
        ? rawServices.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : <String>[];
    final address = (json['address'] ?? '').toString();
    final rawCity = (json['city'] ?? '').toString().trim();
    final rawState = (json['state'] ?? json['stateCode'] ?? '').toString().trim();
    return IrsOfficeModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'IRS Office').toString(),
      address: address,
      distance: dist != null ? '${dist.toStringAsFixed(1)} mi' : '',
      imageAsset: fallbackAsset,
      imageUrl: (json['imageUrl'] ?? json['photoUrl'] ?? json['image'] ?? '').toString(),
      phone: (json['phone'] ?? '1-800-829-1040').toString(),
      hours: (json['hours'] ?? 'Mon–Fri, 8:30 AM – 4:30 PM').toString(),
      lat: lat,
      lng: lng,
      state: rawState,
      city: rawCity.isNotEmpty ? rawCity : _extractCity(address),
      services: parsedServices.isNotEmpty
          ? parsedServices
          : const ['Tax return assistance', 'Payment help', 'Account services'],
    );
  }

  static String _extractCity(String address) {
    final parts = address.split(',').map((e) => e.trim()).toList();
    if (parts.length >= 2) return parts[parts.length - 2];
    return '';
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
