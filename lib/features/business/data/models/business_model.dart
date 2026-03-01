class OpeningHoursEntry {
  final String day;
  final bool isOpen;
  final String openTime;
  final String closeTime;

  const OpeningHoursEntry({
    required this.day,
    required this.isOpen,
    required this.openTime,
    required this.closeTime,
  });

  factory OpeningHoursEntry.fromJson(Map<String, dynamic> json) =>
      OpeningHoursEntry(
        day: json['day'] as String,
        isOpen: json['isOpen'] as bool? ?? false,
        openTime: json['openTime'] as String? ?? '',
        closeTime: json['closeTime'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'day': day,
        'isOpen': isOpen,
        'openTime': openTime,
        'closeTime': closeTime,
      };
}

class Business {
  final String id;
  final String name;
  final String type;
  final String? shortDescription;
  final String? aboutText;
  final List<String>? cuisineTypes;
  final String? priceRange;
  final int? establishedYear;
  final String? logo;
  final String? address;
  final String? city;
  final String? country;
  final String? phone;
  final String? email;
  final String? websiteUrl;
  final List<OpeningHoursEntry>? openingHours;
  final bool? enableDineIn;
  final bool? enableTakeaway;
  final bool? enableDelivery;
  final String currency;
  final String? currencySymbol;
  final String createdAt;

  const Business({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    required this.createdAt,
    this.shortDescription,
    this.aboutText,
    this.cuisineTypes,
    this.priceRange,
    this.establishedYear,
    this.logo,
    this.address,
    this.city,
    this.country,
    this.phone,
    this.email,
    this.websiteUrl,
    this.openingHours,
    this.enableDineIn,
    this.enableTakeaway,
    this.enableDelivery,
    this.currencySymbol,
  });

  factory Business.fromJson(Map<String, dynamic> json) => Business(
        id: json['id'].toString(),
        name: json['name'] as String,
        type: json['type'] as String? ?? 'restaurant',
        currency: json['currency'] as String? ?? 'USD',
        createdAt: json['created_at'] as String? ?? '',
        shortDescription: json['short_description'] as String?,
        aboutText: json['about_text'] as String?,
        cuisineTypes: (json['cuisine_types'] as List?)?.cast<String>(),
        priceRange: json['price_range'] as String?,
        establishedYear: json['established_year'] as int?,
        logo: json['logo'] as String?,
        address:
            json['address_line'] as String? ?? json['address'] as String?,
        city: json['city'] as String?,
        country: json['country'] as String?,
        phone: json['phone'] as String?,
        email: json['email'] as String?,
        websiteUrl: json['website_url'] as String?,
        openingHours: (json['opening_hours'] as List?)
            ?.map((e) =>
                OpeningHoursEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        enableDineIn: json['enable_dine_in'] as bool?,
        enableTakeaway: json['enable_takeaway'] as bool?,
        enableDelivery: json['enable_delivery'] as bool?,
        currencySymbol: json['currency_symbol'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'type': type,
        'currency': currency,
        if (shortDescription != null) 'short_description': shortDescription,
        if (aboutText != null) 'about_text': aboutText,
        if (cuisineTypes != null) 'cuisine_types': cuisineTypes,
        if (priceRange != null) 'price_range': priceRange,
        if (establishedYear != null) 'established_year': establishedYear,
        if (logo != null) 'logo': logo,
        if (address != null) 'address_line': address,
        if (city != null) 'city': city,
        if (country != null) 'country': country,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (websiteUrl != null) 'website_url': websiteUrl,
        if (openingHours != null)
          'opening_hours':
              openingHours!.map((e) => e.toJson()).toList(),
        if (enableDineIn != null) 'enable_dine_in': enableDineIn,
        if (enableTakeaway != null) 'enable_takeaway': enableTakeaway,
        if (enableDelivery != null) 'enable_delivery': enableDelivery,
        if (currencySymbol != null) 'currency_symbol': currencySymbol,
      };
}
