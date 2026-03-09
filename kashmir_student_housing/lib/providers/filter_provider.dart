import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/property_model.dart';

part 'filter_provider.g.dart';

class PropertyFilterState {
  final int? minPrice;
  final int? maxPrice;
  final RoomType? roomType;
  final String? district;
  final String? universityId;
  final int? maxDistanceMeters;
  final List<String> amenities;

  const PropertyFilterState({
    this.minPrice,
    this.maxPrice,
    this.roomType,
    this.district,
    this.universityId,
    this.maxDistanceMeters,
    this.amenities = const [],
  });

  PropertyFilterState copyWith({
    int? minPrice,
    int? maxPrice,
    RoomType? roomType,
    String? district,
    String? universityId,
    int? maxDistanceMeters,
    List<String>? amenities,
    bool clearRoomType = false,
    bool clearDistrict = false,
    bool clearUniversity = false,
    bool clearDistance = false,
  }) {
    return PropertyFilterState(
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      roomType: clearRoomType ? null : roomType ?? this.roomType,
      district: clearDistrict ? null : district ?? this.district,
      universityId: clearUniversity ? null : universityId ?? this.universityId,
      maxDistanceMeters: clearDistance ? null : maxDistanceMeters ?? this.maxDistanceMeters,
      amenities: amenities ?? this.amenities,
    );
  }
}

@riverpod
class FilterState extends _$FilterState {
  @override
  PropertyFilterState build() => const PropertyFilterState();

  void setPriceRange({int? min, int? max}) {
    state = state.copyWith(minPrice: min, maxPrice: max);
  }

  void setRoomType(RoomType? roomType) {
    state = state.copyWith(roomType: roomType, clearRoomType: roomType == null);
  }

  void setDistrict(String? district) {
    state = state.copyWith(district: district, clearDistrict: district == null);
  }

  void setUniversity(String? universityId) {
    state = state.copyWith(
      universityId: universityId,
      clearUniversity: universityId == null,
    );
  }

  void setMaxDistanceMeters(int? meters) {
    state = state.copyWith(
      maxDistanceMeters: meters,
      clearDistance: meters == null,
    );
  }

  void setAmenities(List<String> amenities) {
    state = state.copyWith(amenities: amenities);
  }

  void clear() {
    state = const PropertyFilterState();
  }
}
