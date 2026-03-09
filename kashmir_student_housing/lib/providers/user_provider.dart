import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/user_model.dart';
import '../repositories/user_repository.dart';
import 'auth_provider.dart';

part 'user_provider.g.dart';

@riverpod
UserRepository userRepository(Ref ref) {
  return UserRepository();
}

@riverpod
Future<UserModel?> currentUser(Ref ref) async {
  final authUser = ref.watch(authUserProvider);
  if (authUser == null) return null;
  return ref.watch(userRepositoryProvider).getById(authUser.id);
}

@riverpod
UserRole? currentUserRole(Ref ref) {
  return ref.watch(currentUserProvider).valueOrNull?.role;
}

@riverpod
Future<List<UserModel>> allUsers(Ref ref) async {
  return ref.watch(userRepositoryProvider).getAllUsers();
}

@riverpod
Future<List<OwnerVerification>> pendingOwnerVerifications(Ref ref) async {
  return ref.watch(userRepositoryProvider).getPendingOwnerVerifications();
}

@riverpod
class UserController extends _$UserController {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> saveProfile({
    required String userId,
    required String phone,
    required UserRole role,
    String? name,
    String? email,
    String? universityId,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).upsertUserProfile(
            userId: userId,
            phone: phone,
            role: role,
            name: name,
            email: email,
            universityId: universityId,
          );
      ref.invalidate(currentUserProvider);
    });
  }

  Future<void> reviewOwnerVerification({
    required String userId,
    required OwnerVerificationStatus status,
    required String adminUserId,
    String? reviewNote,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(userRepositoryProvider).reviewOwnerVerification(
            userId: userId,
            status: status,
            adminUserId: adminUserId,
            reviewNote: reviewNote,
          );
      ref.invalidate(pendingOwnerVerificationsProvider);
      ref.invalidate(allUsersProvider);
    });
  }

  Future<void> setRole({
    required String userId,
    required UserRole role,
    required bool verified,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(userRepositoryProvider).updateRole(
            userId: userId,
            role: role,
            verified: verified,
          );
      ref.invalidate(allUsersProvider);
      ref.invalidate(currentUserProvider);
    });
  }
}
