import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/inquiry_model.dart';
import '../models/property_model.dart';

class PropertySearchFilter {
  final int? minPrice;
  final int? maxPrice;
  final RoomType? roomType;
  final String? district;
  final String? universityId;
  final int? maxDistanceMeters;
  final List<String> amenities;

  const PropertySearchFilter({
    this.minPrice,
    this.maxPrice,
    this.roomType,
    this.district,
    this.universityId,
    this.maxDistanceMeters,
    this.amenities = const [],
  });

  Map<String, dynamic> toRpcParams() {
    return {
      'min_price': minPrice,
      'max_price': maxPrice,
      'room_type_filter': roomType == null
          ? null
          : (roomType == RoomType.fullHouse ? 'full-house' : roomType!.name),
      'district_filter': district,
      'university_filter': universityId,
      'max_distance_m': maxDistanceMeters,
      'amenities_filter': amenities,
    };
  }
}

class PropertyRepository {
  PropertyRepository({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<PropertyModel>> searchProperties(PropertySearchFilter filter) async {
    final response = await _client.rpc(
      'search_properties',
      params: filter.toRpcParams(),
    );

    return (response as List)
        .map((row) => PropertyModel.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<List<PropertyModel>> getOwnerProperties(String ownerId) async {
    final response = await _client
        .from('properties')
        .select('''
          *,
          property_images(image_url, display_order),
          property_university_distances(university_id, distance_meters)
        ''')
        .eq('owner_id', ownerId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((row) => PropertyModel.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<List<PropertyModel>> getPendingProperties() async {
    final response = await _client
        .from('properties')
        .select('''
          *,
          property_images(image_url, display_order),
          property_university_distances(university_id, distance_meters)
        ''')
        .eq('approved', false)
        .order('created_at', ascending: true);

    return (response as List)
        .map((row) => PropertyModel.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<PropertyModel> getById(String propertyId) async {
    await _client.rpc('increment_property_views', params: {'property_id': propertyId});

    final response = await _client
        .from('properties')
        .select('''
          *,
          property_images(image_url, display_order),
          property_university_distances(university_id, distance_meters)
        ''')
        .eq('id', propertyId)
        .single();

    return PropertyModel.fromJson(Map<String, dynamic>.from(response));
  }

  Future<void> createWithImages({
    required Map<String, dynamic> propertyData,
    required List<String> imageUrls,
    required List<Map<String, dynamic>> distances,
  }) async {
    await _client.rpc('create_property_with_images', params: {
      'property_data': propertyData,
      'image_urls': imageUrls,
      'distances': distances,
    });
  }

  Future<void> update(String propertyId, Map<String, dynamic> updates) async {
    await _client.from('properties').update(updates).eq('id', propertyId);
  }

  Future<void> delete(String propertyId) async {
    await _client.from('properties').delete().eq('id', propertyId);
  }

  Future<void> setApproval({
    required String propertyId,
    required bool approved,
  }) async {
    await _client.from('properties').update({
      'approved': approved,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', propertyId);
  }

  Future<void> addInquiry({
    required String propertyId,
    required String studentId,
    required String? message,
  }) async {
    await _client.from('inquiries').insert({
      'property_id': propertyId,
      'student_id': studentId,
      'message': message,
      'status': InquiryStatus.pending.name,
    });
  }

  Future<void> updateInquiryStatus({
    required String inquiryId,
    required InquiryStatus status,
    String? ownerReply,
  }) async {
    await _client.rpc('update_inquiry_status', params: {
      'inquiry_id': inquiryId,
      'next_status': status.name,
      'reply_text': ownerReply,
    });
  }

  Future<List<InquiryModel>> getMyInquiries(String userId) async {
    final studentResponse = await _client
        .from('inquiries')
        .select()
        .eq('student_id', userId)
        .order('created_at', ascending: false);

    final ownerPropertyRows = await _client
        .from('properties')
        .select('id')
        .eq('owner_id', userId);

    List ownerInquiryRows = const [];
    final ownerPropertyIds = (ownerPropertyRows as List)
        .map((row) => (row as Map<String, dynamic>)['id'] as String)
        .toList();

    if (ownerPropertyIds.isNotEmpty) {
      ownerInquiryRows = await _client
          .from('inquiries')
          .select()
          .inFilter('property_id', ownerPropertyIds);
    }

    final merged = <String, Map<String, dynamic>>{};
    for (final row in (studentResponse as List)) {
      final mapped = Map<String, dynamic>.from(row as Map);
      merged[mapped['id'] as String] = mapped;
    }
    for (final row in ownerInquiryRows) {
      final mapped = Map<String, dynamic>.from(row as Map);
      merged[mapped['id'] as String] = mapped;
    }

    final list = merged.values.toList()
      ..sort((a, b) {
        final aTs = DateTime.parse(a['created_at'] as String);
        final bTs = DateTime.parse(b['created_at'] as String);
        return bTs.compareTo(aTs);
      });

    return list
        .map((row) => InquiryModel.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<void> toggleWishlist({
    required String userId,
    required String propertyId,
  }) async {
    final existing = await _client
        .from('wishlists')
        .select('user_id')
        .eq('user_id', userId)
        .eq('property_id', propertyId)
        .maybeSingle();

    if (existing == null) {
      await _client.from('wishlists').insert({
        'user_id': userId,
        'property_id': propertyId,
      });
      return;
    }

    await _client
        .from('wishlists')
        .delete()
        .eq('user_id', userId)
        .eq('property_id', propertyId);
  }

  Future<List<String>> getWishlistPropertyIds(String userId) async {
    final response = await _client
        .from('wishlists')
        .select('property_id')
        .eq('user_id', userId);

    return (response as List)
        .map((row) => (row as Map<String, dynamic>)['property_id'] as String)
        .toList();
  }

  Future<List<PropertyModel>> getPropertiesByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];

    final response = await _client
        .from('properties')
        .select('''
          *,
          property_images(image_url, display_order),
          property_university_distances(university_id, distance_meters)
        ''')
        .inFilter('id', ids)
        .order('created_at', ascending: false);

    return (response as List)
        .map((row) => PropertyModel.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }
}
