import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_model.dart';

class UserRepository {
  UserRepository({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<UserModel?> getById(String userId) async {
    final response = await _client
        .from('users')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response == null) return null;
    return UserModel.fromJson(Map<String, dynamic>.from(response));
  }

  Future<List<UserModel>> getAllUsers() async {
    final response = await _client.from('users').select().order('created_at');
    return (response as List)
        .map((row) => UserModel.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<void> updateRole({
    required String userId,
    required UserRole role,
    required bool verified,
  }) async {
    await _client.from('users').update({
      'role': role.name,
      'verified': verified,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', userId);
  }

  Future<void> submitOwnerVerification({
    required String userId,
    required String idDocUrl,
  }) async {
    await _client.from('owner_verifications').upsert({
      'user_id': userId,
      'id_doc_url': idDocUrl,
      'status': OwnerVerificationStatus.pending.name,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<OwnerVerification>> getPendingOwnerVerifications() async {
    final response = await _client
        .from('owner_verifications')
        .select()
        .eq('status', OwnerVerificationStatus.pending.name)
        .order('created_at', ascending: true);

    return (response as List)
        .map((row) => OwnerVerification.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<void> reviewOwnerVerification({
    required String userId,
    required OwnerVerificationStatus status,
    required String adminUserId,
    String? reviewNote,
  }) async {
    await _client.from('owner_verifications').update({
      'status': status.name,
      'reviewed_by': adminUserId,
      'review_note': reviewNote,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('user_id', userId);

    if (status == OwnerVerificationStatus.approved) {
      await updateRole(userId: userId, role: UserRole.owner, verified: true);
    }
  }
}
