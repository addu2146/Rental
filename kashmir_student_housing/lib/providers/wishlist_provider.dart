import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/property_model.dart';
import 'auth_provider.dart';
import 'property_provider.dart';

part 'wishlist_provider.g.dart';

@riverpod
Future<Set<String>> wishlistPropertyIds(Ref ref) async {
  final user = ref.watch(authUserProvider);
  if (user == null) return <String>{};

  final ids = await ref.watch(propertyRepositoryProvider).getWishlistPropertyIds(user.id);
  return ids.toSet();
}

@riverpod
bool isPropertyWishlisted(Ref ref, String propertyId) {
  final ids = ref.watch(wishlistPropertyIdsProvider).valueOrNull ?? <String>{};
  return ids.contains(propertyId);
}

@riverpod
Future<List<PropertyModel>> wishlistProperties(Ref ref) async {
  final user = ref.watch(authUserProvider);
  if (user == null) return const [];

  final ids = await ref.watch(propertyRepositoryProvider).getWishlistPropertyIds(user.id);
  return ref.watch(propertyRepositoryProvider).getPropertiesByIds(ids);
}

@riverpod
class WishlistController extends _$WishlistController {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> toggle(String propertyId) async {
    final user = ref.read(authUserProvider);
    if (user == null) {
      throw Exception('Sign in required to manage wishlist.');
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(propertyRepositoryProvider).toggleWishlist(
            userId: user.id,
            propertyId: propertyId,
          );
      ref.invalidate(wishlistPropertyIdsProvider);
    });
  }
}
