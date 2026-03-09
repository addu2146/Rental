import 'dart:convert';

enum RoomType { single, shared, hostel, fullHouse }

class PropertyUniversityDistance {
  final String universityId;
  final int distanceMeters;

  const PropertyUniversityDistance({
    required this.universityId,
    required this.distanceMeters,
  });

  factory PropertyUniversityDistance.fromJson(Map<String, dynamic> json) {
    return PropertyUniversityDistance(
      universityId: json['university_id'] as String,
      distanceMeters: json['distance_meters'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'university_id': universityId,
      'distance_meters': distanceMeters,
    };
  }
}

class PropertyModel {
  final String id;
  final String ownerId;
  final String title;
  final String description;
  final int price;
  final int? deposit;
  final String address;
  final String district;
  final double lat;
  final double lng;
  final RoomType roomType;
  final int capacity;
  final List<String> amenities;
  final bool available;
  final bool approved;
  final DateTime? featuredUntil;
  final int views;
  final List<String> imageUrls;
  final List<PropertyUniversityDistance> distances;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PropertyModel({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.price,
    required this.address,
    required this.district,
    required this.lat,
    required this.lng,
    required this.roomType,
    required this.capacity,
    required this.amenities,
    required this.available,
    required this.approved,
    required this.views,
    required this.imageUrls,
    required this.distances,
    required this.createdAt,
    required this.updatedAt,
    this.deposit,
    this.featuredUntil,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    final imageRows = (json['property_images'] as List?) ?? const [];
    final distanceRows = (json['property_university_distances'] as List?) ?? const [];

    return PropertyModel(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      price: json['price'] as int,
      deposit: json['deposit'] as int?,
      address: json['address'] as String,
      district: json['district'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      roomType: _toRoomType(json['room_type'] as String? ?? 'shared'),
      capacity: json['capacity'] as int? ?? 1,
      amenities: (json['amenities'] as List?)?.map((e) => '$e').toList() ?? const [],
      available: json['available'] as bool? ?? true,
      approved: json['approved'] as bool? ?? false,
      featuredUntil: json['featured_until'] == null
          ? null
          : DateTime.parse(json['featured_until'] as String),
      views: json['views'] as int? ?? 0,
      imageUrls: imageRows
          .map((e) => (e as Map<String, dynamic>)['image_url'] as String)
          .toList(),
      distances: distanceRows
          .map((e) => PropertyUniversityDistance.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'title': title,
      'description': description,
      'price': price,
      'deposit': deposit,
      'address': address,
      'district': district,
      'lat': lat,
      'lng': lng,
      'room_type': roomType.name == 'fullHouse' ? 'full-house' : roomType.name,
      'capacity': capacity,
      'amenities': amenities,
      'available': available,
      'approved': approved,
      'featured_until': featuredUntil?.toIso8601String(),
      'views': views,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static RoomType _toRoomType(String value) {
    switch (value) {
      case 'single':
        return RoomType.single;
      case 'hostel':
        return RoomType.hostel;
      case 'full-house':
        return RoomType.fullHouse;
      default:
        return RoomType.shared;
    }
  }

  @override
  String toString() => jsonEncode(toJson());
}
