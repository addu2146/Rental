import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../providers/property_provider.dart';
import '../../../providers/wishlist_provider.dart';
import '../widgets/amenities_grid.dart';
import '../widgets/contact_owner_button.dart';
import '../widgets/image_carousel.dart';
import '../widgets/property_map_widget.dart';

class PropertyDetailScreen extends ConsumerWidget {
  const PropertyDetailScreen({
    super.key,
    required this.propertyId,
  });

  final String propertyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final propertyAsync = ref.watch(propertyDetailProvider(propertyId));

    return Scaffold(
      body: propertyAsync.when(
        data: (property) {
          final isWishlisted = ref.watch(isPropertyWishlistedProvider(propertyId));

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: ImageCarousel(images: property.imageUrls),
                ),
                actions: [
                  IconButton(
                    onPressed: () => ref.read(wishlistControllerProvider.notifier).toggle(property.id),
                    icon: Icon(
                      isWishlisted ? Icons.favorite : Icons.favorite_border,
                      color: isWishlisted ? Colors.red : null,
                    ),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(property.title, style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      Text(
                        '${Formatters.inr(property.price)}/month',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (property.deposit != null) ...[
                        const SizedBox(height: 4),
                        Text('Deposit: ${Formatters.inr(property.deposit!)}'),
                      ],
                      const SizedBox(height: 16),
                      Text('${property.address}, ${property.district}'),
                      const SizedBox(height: 16),
                      Text('Description', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(property.description),
                      const SizedBox(height: 16),
                      Text('Amenities', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      AmenitiesGrid(amenities: property.amenities),
                      const SizedBox(height: 16),
                      Text('Location', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      PropertyMapWidget(latitude: property.lat, longitude: property.lng),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () => _openInquiryDialog(context, ref, property.id),
                        icon: const Icon(Icons.mail_outline),
                        label: const Text('Send Inquiry'),
                      ),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const LoadingIndicator(),
        error: (error, _) => AppErrorView(message: '$error'),
      ),
      bottomNavigationBar: propertyAsync.when(
        data: (property) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ContactOwnerButton(
              phone: '919876543210',
              propertyTitle: property.title,
            ),
          ),
        ),
        loading: () => null,
        error: (_, __) => null,
      ),
    );
  }

  Future<void> _openInquiryDialog(BuildContext context, WidgetRef ref, String propertyId) async {
    final controller = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Contact Owner'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Message (optional)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Send')),
        ],
      ),
    );

    if (result != true) return;

    try {
      await ref.read(propertyControllerProvider.notifier).submitInquiry(
            propertyId: propertyId,
            message: controller.text.trim().isEmpty ? null : controller.text.trim(),
          );

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inquiry sent to owner.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }
}
