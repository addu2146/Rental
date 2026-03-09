import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/property_provider.dart';
import '../../../providers/user_provider.dart';
import '../../../services/payment_service.dart';

class MyListingsScreen extends ConsumerStatefulWidget {
  const MyListingsScreen({super.key});

  @override
  ConsumerState<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends ConsumerState<MyListingsScreen> {
  PaymentService? _paymentService;
  StreamSubscription<PaymentResult>? _subscription;

  @override
  void initState() {
    super.initState();

    if (!kIsWeb && ApiConstants.razorpayKeyId.isNotEmpty) {
      _paymentService = PaymentService(razorpayKeyId: ApiConstants.razorpayKeyId);
      _subscription = _paymentService!.results.listen((result) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message ?? result.status.name.toUpperCase())),
        );

        if (result.status == PaymentStatus.paid) {
          ref.invalidate(ownerPropertiesProvider);
        }
      });
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _paymentService?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listings = ref.watch(ownerPropertiesProvider);
    final user = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('My Listings')),
      body: listings.when(
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('No listings created yet.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, index) {
              final item = items[index];
              final isFeatured = item.featuredUntil != null && item.featuredUntil!.isAfter(DateTime.now());

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text('${Formatters.inr(item.price)}/month'),
                      const SizedBox(height: 6),
                      Text(item.approved ? 'Approved' : 'Pending Approval'),
                      if (isFeatured)
                        Text('Featured until ${Formatters.dateTime(item.featuredUntil!)}'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          OutlinedButton(
                            onPressed: () => context.push('/edit-property/${item.id}'),
                            child: const Text('Edit'),
                          ),
                          const SizedBox(width: 8),
                          if (!isFeatured)
                            ElevatedButton(
                              onPressed: _paymentService == null
                                  ? null
                                  : () => _startFeaturePayment(
                                        propertyId: item.id,
                                        ownerId: item.ownerId,
                                        phone: user?.phone ?? '+919876543210',
                                        email: user?.email,
                                      ),
                              child: Text('Feature (${AppConstants.featuredPriceInPaise ~/ 100})'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemCount: items.length,
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
      ),
    );
  }

  Future<void> _startFeaturePayment({
    required String propertyId,
    required String ownerId,
    required String phone,
    String? email,
  }) async {
    if (_paymentService == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payments are not available on this platform.')),
      );
      return;
    }

    try {
      await _paymentService!.startFeaturedPayment(
        propertyId: propertyId,
        ownerId: ownerId,
        amountPaise: AppConstants.featuredPriceInPaise,
        prefillPhone: phone,
        prefillEmail: email,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }
}
