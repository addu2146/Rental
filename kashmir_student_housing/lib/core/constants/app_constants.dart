class AppConstants {
  const AppConstants._();

  static const appName = 'Kashmir Student Housing';
  static const featuredPriceInPaise = 79900;
  static const featuredDurationDays = 30;
  static const maxPropertyImages = 5;
  static const maxImageSizeMb = 5;
  static const defaultCurrencySymbol = 'INR';

  static const universities = <UniversityAnchor>[
    UniversityAnchor(
      id: 'ku',
      name: 'University of Kashmir',
      city: 'Srinagar',
      latitude: 34.1261,
      longitude: 74.8362,
    ),
    UniversityAnchor(
      id: 'iust',
      name: 'Islamic University of Science and Technology',
      city: 'Awantipora',
      latitude: 33.9252,
      longitude: 75.0154,
    ),
    UniversityAnchor(
      id: 'nit_sgr',
      name: 'NIT Srinagar',
      city: 'Srinagar',
      latitude: 34.1250,
      longitude: 74.8376,
    ),
  ];
}

class UniversityAnchor {
  final String id;
  final String name;
  final String city;
  final double latitude;
  final double longitude;

  const UniversityAnchor({
    required this.id,
    required this.name,
    required this.city,
    required this.latitude,
    required this.longitude,
  });
}
