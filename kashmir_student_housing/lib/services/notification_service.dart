import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationService {
  NotificationService({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  final _messaging = FirebaseMessaging.instance;

  Future<void> initializeForUser(String userId) async {
    await _messaging.requestPermission();
    final token = await _messaging.getToken();

    if (token != null) {
      await _client.from('user_push_tokens').upsert({
        'user_id': userId,
        'fcm_token': token,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id');
    }

    FirebaseMessaging.onMessage.listen((message) {
      // Hook for in-app banners/local notifications.
      // Keep side effects minimal at service layer.
    });
  }

  Future<void> dispatchTransactionalEvent({
    required String userId,
    required String eventType,
    required Map<String, dynamic> payload,
  }) async {
    await _client.functions.invoke(
      'dispatch_notification',
      body: {
        'user_id': userId,
        'event_type': eventType,
        'payload': payload,
      },
    );
  }
}
