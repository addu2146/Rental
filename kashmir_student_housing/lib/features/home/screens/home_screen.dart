import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../models/user_model.dart';
import '../../../providers/property_provider.dart';
import '../../../providers/user_provider.dart';
import '../widgets/property_card.dart';
import '../widgets/search_bar_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final propertiesAsync = ref.watch(propertiesProvider);
    final role = ref.watch(currentUserRoleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Housing'),
        actions: [
          IconButton(
            onPressed: () => context.push('/filters'),
            icon: const Icon(Icons.tune),
          ),
          IconButton(
            onPressed: () => context.push('/wishlist'),
            icon: const Icon(Icons.favorite_outline),
          ),
          IconButton(
            onPressed: () => context.push('/profile'),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SearchBarWidget(
              controller: _searchController,
              onSubmitted: (_) {
                ref.invalidate(propertiesProvider);
              },
            ),
          ),
          Expanded(
            child: propertiesAsync.when(
              data: (properties) {
                if (properties.isEmpty) {
                  return const EmptyState(
                    title: 'No listings found',
                    subtitle: 'Try adjusting filters or check back later.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(propertiesProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    itemCount: properties.length,
                    itemBuilder: (context, index) => PropertyCard(property: properties[index]),
                  ),
                );
              },
              loading: () => const LoadingIndicator(label: 'Loading listings...'),
              error: (error, _) => AppErrorView(
                message: '$error',
                onRetry: () => ref.invalidate(propertiesProvider),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: (role == UserRole.owner || role == UserRole.admin)
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/add-property'),
              icon: const Icon(Icons.add),
              label: const Text('Add Property'),
            )
          : null,
    );
  }
}
