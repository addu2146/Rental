import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../models/property_model.dart';

class ApprovalCard extends StatelessWidget {
  const ApprovalCard({
    super.key,
    required this.property,
    required this.onApprove,
    required this.onReject,
  });

  final PropertyModel property;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(property.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('${Formatters.inr(property.price)}/month'),
            const SizedBox(height: 4),
            Text('${property.address}, ${property.district}'),
            const SizedBox(height: 10),
            Row(
              children: [
                OutlinedButton(onPressed: onReject, child: const Text('Reject')),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: onApprove, child: const Text('Approve')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
