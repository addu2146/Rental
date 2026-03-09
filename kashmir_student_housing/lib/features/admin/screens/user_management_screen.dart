import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/user_model.dart';
import '../../../providers/user_provider.dart';

class UserManagementScreen extends ConsumerWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(allUsersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      body: usersAsync.when(
        data: (users) {
          if (users.isEmpty) {
            return const Center(child: Text('No users found.'));
          }

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(user.name ?? user.phone),
                  subtitle: Text('${user.phone} | ${user.role.name.toUpperCase()}'),
                  trailing: user.role == UserRole.owner
                      ? Chip(
                          label: Text(user.verified ? 'VERIFIED' : 'UNVERIFIED'),
                        )
                      : null,
                  onTap: () => _showRoleDialog(context, ref, user),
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

  Future<void> _showRoleDialog(
    BuildContext context,
    WidgetRef ref,
    UserModel user,
  ) async {
    UserRole selectedRole = user.role;

    final approved = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Manage ${user.name ?? user.phone}'),
        content: DropdownButtonFormField<UserRole>(
          value: selectedRole,
          items: UserRole.values
              .map((role) => DropdownMenuItem(value: role, child: Text(role.name.toUpperCase())))
              .toList(),
          onChanged: (value) {
            if (value != null) selectedRole = value;
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );

    if (approved != true) return;

    await ref.read(userControllerProvider.notifier).setRole(
          userId: user.id,
          role: selectedRole,
          verified: true,
        );
  }
}
