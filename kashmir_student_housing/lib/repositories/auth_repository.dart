import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/extensions.dart';
import '../models/user_model.dart';

class AuthRepository {
  AuthRepository({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  User? get currentAuthUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<void> signInWithPhone(String phone) async {
    await _client.auth.signInWithOtp(
      phone: phone.asIndianPhone(),
      shouldCreateUser: true,
    );
  }

  Future<User> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    final response = await _client.auth.verifyOTP(
      phone: phone.asIndianPhone(),
      token: otp,
      type: OtpType.sms,
    );

    final user = response.user;
    if (user == null) {
      throw const AuthException('OTP verification succeeded but no user session was returned.');
    }
    return user;
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<void> upsertUserProfile({
    required String userId,
    required String phone,
    required UserRole role,
    String? name,
    String? email,
    String? universityId,
  }) async {
    final existing = await _client
        .from('users')
        .select('id')
        .eq('id', userId)
        .maybeSingle();

    final payload = {
      'id': userId,
      'phone': phone.asIndianPhone(),
      'name': name,
      'email': email,
      'role': role.name,
      'university_id': universityId,
      'verified': role == UserRole.student,
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (existing == null) {
      await _client.from('users').insert({
        ...payload,
        'created_at': DateTime.now().toIso8601String(),
      });
      return;
    }

    await _client.from('users').update(payload).eq('id', userId);
  }
}
