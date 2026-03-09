import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../models/inquiry_model.dart';
import '../../../models/user_model.dart';
import '../../../providers/property_provider.dart';
import '../../../providers/user_provider.dart';

class InquiriesScreen extends ConsumerWidget {
  const InquiriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inquiriesAsync = ref.watch(myInquiriesProvider);
    final role = ref.watch(currentUserRoleProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Inquiries')),
      body: inquiriesAsync.when(
        data: (inquiries) {
          if (inquiries.isEmpty) {
            return const Center(child: Text('No inquiries found.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemCount: inquiries.length,
            itemBuilder: (context, index) {
              final item = inquiries[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Property: ${item.propertyId}'),
                      const SizedBox(height: 4),
                      Text(item.message ?? 'No message provided.'),
                      const SizedBox(height: 8),
                      Text('Created: ${Formatters.dateTime(item.createdAt)}'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Chip(label: Text(item.status.name.toUpperCase())),
                          const Spacer(),
                          if (role == UserRole.owner || role == UserRole.admin)
                            DropdownButton<InquiryStatus>(
                              value: item.status,
                              onChanged: (status) async {
                                if (status == null) return;
                                await ref.read(propertyControllerProvider.notifier).updateInquiry(
                                      inquiryId: item.id,
                                      status: status,
                                    );
                              },
                              items: InquiryStatus.values
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(s.name.toUpperCase()),
                                    ),
                                  )
                                  .toList(),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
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
