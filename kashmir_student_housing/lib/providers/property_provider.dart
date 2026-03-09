import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/inquiry_model.dart';
import '../models/property_model.dart';
import '../providers/auth_provider.dart';
import '../repositories/property_repository.dart';
import '../repositories/storage_repository.dart';
import '../services/image_service.dart';
import '../services/location_service.dart';
import 'filter_provider.dart';

part 'property_provider.g.dart';

@riverpod
PropertyRepository propertyRepository(Ref ref) {
  return PropertyRepository();
}

@riverpod
StorageRepository storageRepository(Ref ref) {
  return StorageRepository();
}

@riverpod
LocationService locationService(Ref ref) {
  return LocationService();
}

@riverpod
ImageService imageService(Ref ref) {
  final storage = ref.watch(storageRepositoryProvider);
  return ImageService(storage);
}

@riverpod
Future<List<PropertyModel>> properties(Ref ref) async {
  final filter = ref.watch(filterStateProvider);
  final searchFilter = PropertySearchFilter(
    minPrice: filter.minPrice,
    maxPrice: filter.maxPrice,
    roomType: filter.roomType,
    district: filter.district,
    universityId: filter.universityId,
    maxDistanceMeters: filter.maxDistanceMeters,
    amenities: filter.amenities,
  );

  return ref.watch(propertyRepositoryProvider).searchProperties(searchFilter);
}

@riverpod
Future<PropertyModel> propertyDetail(Ref ref, String propertyId) async {
  return ref.watch(propertyRepositoryProvider).getById(propertyId);
}

@riverpod
Future<List<PropertyModel>> ownerProperties(Ref ref) async {
  final user = ref.watch(authUserProvider);
  if (user == null) return const [];
  return ref.watch(propertyRepositoryProvider).getOwnerProperties(user.id);
}

@riverpod
Future<List<PropertyModel>> pendingProperties(Ref ref) async {
  return ref.watch(propertyRepositoryProvider).getPendingProperties();
}

@riverpod
Future<List<InquiryModel>> myInquiries(Ref ref) async {
  final user = ref.watch(authUserProvider);
  if (user == null) return const [];
  return ref.watch(propertyRepositoryProvider).getMyInquiries(user.id);
}

@riverpod
class PropertyController extends _$PropertyController {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> createProperty({
    required Map<String, dynamic> propertyData,
    required List<XFile> images,
    required double lat,
    required double lng,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final tempPropertyId = DateTime.now().millisecondsSinceEpoch.toString();
      final uploaded = await ref.read(imageServiceProvider).uploadPropertyImages(
            images: images,
            propertyId: tempPropertyId,
          );

      final distances = ref.read(locationServiceProvider).computeDistancesForUniversities(
            propertyLat: lat,
            propertyLng: lng,
          );

      await ref.read(propertyRepositoryProvider).createWithImages(
            propertyData: propertyData,
            imageUrls: uploaded,
            distances: distances,
          );

      ref.invalidate(propertiesProvider);
      ref.invalidate(ownerPropertiesProvider);
    });
  }

  Future<void> updateProperty(String propertyId, Map<String, dynamic> updates) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(propertyRepositoryProvider).update(propertyId, updates);
      ref.invalidate(propertyDetailProvider(propertyId));
      ref.invalidate(propertiesProvider);
      ref.invalidate(ownerPropertiesProvider);
    });
  }

  Future<void> setPropertyApproval({
    required String propertyId,
    required bool approved,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(propertyRepositoryProvider).setApproval(
            propertyId: propertyId,
            approved: approved,
          );
      ref.invalidate(pendingPropertiesProvider);
      ref.invalidate(propertiesProvider);
      ref.invalidate(ownerPropertiesProvider);
    });
  }

  Future<void> submitInquiry({
    required String propertyId,
    String? message,
  }) async {
    final user = ref.read(authUserProvider);
    if (user == null) {
      throw Exception('You must sign in to submit an inquiry.');
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(propertyRepositoryProvider).addInquiry(
            propertyId: propertyId,
            studentId: user.id,
            message: message,
          );
      ref.invalidate(myInquiriesProvider);
    });
  }

  Future<void> updateInquiry({
    required String inquiryId,
    required InquiryStatus status,
    String? ownerReply,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(propertyRepositoryProvider).updateInquiryStatus(
            inquiryId: inquiryId,
            status: status,
            ownerReply: ownerReply,
          );
      ref.invalidate(myInquiriesProvider);
    });
  }
}
