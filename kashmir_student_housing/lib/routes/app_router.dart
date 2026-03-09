import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/admin/screens/admin_dashboard_screen.dart';
import '../features/admin/screens/pending_approvals_screen.dart';
import '../features/admin/screens/user_management_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/otp_screen.dart';
import '../features/auth/screens/profile_setup_screen.dart';
import '../features/home/screens/filter_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/profile/screens/inquiries_screen.dart';
import '../features/profile/screens/my_listings_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/profile/screens/wishlist_screen.dart';
import '../features/property/screens/add_property_screen.dart';
import '../features/property/screens/edit_property_screen.dart';
import '../features/property/screens/property_detail_screen.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authUser = ref.watch(authUserProvider);
  final role = ref.watch(currentUserRoleProvider);

  return GoRouter(
    initialLocation: '/home',
    redirect: (context, state) {
      final path = state.matchedLocation;
      final isAuthPath = path == '/login' || path == '/otp';

      if (authUser == null && !isAuthPath) {
        return '/login';
      }

      if (authUser != null && isAuthPath) {
        return '/profile-setup';
      }

      if (authUser != null && path.startsWith('/admin') && role?.name != 'admin') {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/otp',
        builder: (context, state) => OtpScreen(phone: state.uri.queryParameters['phone'] ?? ''),
      ),
      GoRoute(path: '/profile-setup', builder: (context, state) => const ProfileSetupScreen()),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(path: '/filters', builder: (context, state) => const FilterScreen()),
      GoRoute(
        path: '/property/:id',
        builder: (context, state) => PropertyDetailScreen(propertyId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/add-property', builder: (context, state) => const AddPropertyScreen()),
      GoRoute(
        path: '/edit-property/:id',
        builder: (context, state) => EditPropertyScreen(propertyId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/my-listings', builder: (context, state) => const MyListingsScreen()),
      GoRoute(path: '/wishlist', builder: (context, state) => const WishlistScreen()),
      GoRoute(path: '/inquiries', builder: (context, state) => const InquiriesScreen()),
      GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
      GoRoute(path: '/admin/dashboard', builder: (context, state) => const AdminDashboardScreen()),
      GoRoute(
        path: '/admin/pending-approvals',
        builder: (context, state) => const PendingApprovalsScreen(),
      ),
      GoRoute(
        path: '/admin/users',
        builder: (context, state) => const UserManagementScreen(),
      ),
    ],
  );
});
