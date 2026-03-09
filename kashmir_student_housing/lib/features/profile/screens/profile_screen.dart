import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/user_provider.dart';
import '../widgets/profile_stats_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentUserProvider);
    final role = ref.watch(currentUserRoleProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: profileAsync.when(
        data: (user) {
          if (user == null) {
            return const Center(child: Text('No user profile found.'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              CircleAvatar(
                radius: 32,
                child: Text((user.name ?? 'U').substring(0, 1).toUpperCase()),
              ),
              const SizedBox(height: 12),
              Text(user.name ?? 'Unnamed', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(user.phone),
              if ((user.email ?? '').isNotEmpty) Text(user.email!),
              const SizedBox(height: 16),
              ProfileStatsCard(
                label: 'Role',
                value: user.role.name.toUpperCase(),
                icon: Icons.badge_outlined,
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.home_work_outlined),
                title: const Text('My Listings'),
                onTap: () => context.push('/my-listings'),
              ),
              ListTile(
                leading: const Icon(Icons.favorite_outline),
                title: const Text('Wishlist'),
                onTap: () => context.push('/wishlist'),
              ),
              ListTile(
                leading: const Icon(Icons.mark_email_unread_outlined),
                title: const Text('Inquiries'),
                onTap: () => context.push('/inquiries'),
              ),
              if (role == UserRole.admin)
                ListTile(
                  leading: const Icon(Icons.admin_panel_settings_outlined),
                  title: const Text('Admin Dashboard'),
                  onTap: () => context.push('/admin/dashboard'),
                ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(authControllerProvider.notifier).signOut();
                  if (context.mounted) context.go('/login');
                },
                icon: const Icon(Icons.logout),
                label: const Text('Sign Out'),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
      ),
    );
  }
}
