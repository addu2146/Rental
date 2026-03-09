import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/property_provider.dart';
import '../widgets/approval_card.dart';

class PendingApprovalsScreen extends ConsumerWidget {
  const PendingApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingPropertiesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pending Approvals')),
      body: pendingAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('No pending properties.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              return ApprovalCard(
                property: item,
                onApprove: () async {
                  await ref.read(propertyControllerProvider.notifier).setPropertyApproval(
                        propertyId: item.id,
                        approved: true,
                      );
                },
                onReject: () async {
                  await ref.read(propertyControllerProvider.notifier).setPropertyApproval(
                        propertyId: item.id,
                        approved: false,
                      );
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
      ),
    );
  }
}
