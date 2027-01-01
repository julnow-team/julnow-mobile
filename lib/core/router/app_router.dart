import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/session_provider.dart';
import '../../features/auth/presentation/verify_screen.dart';
import '../../features/booking/presentation/booking_detail_screen.dart';
import '../../features/booking/presentation/booking_screen.dart';
import '../../features/booking/presentation/my_bookings_screen.dart';
import '../../features/chat/presentation/messages_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/listing/presentation/listing_detail_screen.dart';
import '../../features/onboarding/presentation/start_screen.dart';
import '../../features/owner/presentation/account_drawer.dart';
import '../../features/owner/presentation/listing_form_screen.dart';
import '../../features/owner/presentation/my_properties_screen.dart';
import '../../features/owner/presentation/owner_mode_provider.dart';
import '../../features/plan/presentation/cards_screen.dart';
import '../../features/plan/presentation/checkout_screen.dart';
import '../../features/plan/presentation/plans_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/settings_screen.dart';
import '../../features/wishlist/presentation/saved_screen.dart';
import '../l10n/locale_provider.dart';
import '../widgets/app_bottom_nav.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Get Started shows on the first start only
  final seen = ref.read(prefsProvider).getBool(startSeenKey) ?? false;

  // Owner mode opens on My Properties
  final ownerMode = ref.read(prefsProvider).getBool(ownerModeKey) ?? false;
  final home = ownerMode ? '/my-properties' : '/';

  return GoRouter(
    initialLocation: seen ? home : '/start',
    routes: [
      // The tabs with the bottom nav. Each one keeps its state.
      // Branches are in the same order as NavTab.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => Consumer(
          builder: (context, ref, _) => Scaffold(
            drawer: ref.watch(loggedInProvider) ? const AccountDrawer() : null,
            extendBody: true,
            body: shell,
            bottomNavigationBar: AppBottomNav(
              selected: NavTab.values[shell.currentIndex],
              onTap: (tab) => shell.goBranch(tab.index),
            ),
          ),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/saved',
                builder: (context, state) => const SavedScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/messages',
                builder: (context, state) => const MessagesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bookings',
                builder: (context, state) => const MyBookingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const EditProfileScreen(),
      ),
      // The same screen for owner mode, which is outside the tabs
      GoRoute(
        path: '/owner-settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/bookings/:id',
        builder: (context, state) => BookingDetailScreen(
          id: int.tryParse(state.pathParameters['id']!) ?? 0,
        ),
      ),
      GoRoute(
        path: '/my-properties',
        builder: (context, state) => const MyPropertiesScreen(),
      ),
      GoRoute(
        path: '/my-properties/new',
        builder: (context, state) => const ListingFormScreen(),
      ),
      GoRoute(
        path: '/my-properties/:id/edit',
        builder: (context, state) => ListingFormScreen(
          id: int.tryParse(state.pathParameters['id']!) ?? 0,
        ),
      ),
      GoRoute(path: '/plans', builder: (context, state) => const PlansScreen()),
      GoRoute(
        path: '/payment-methods',
        builder: (context, state) => const CardsScreen(),
      ),
      GoRoute(
        path: '/checkout/:plan',
        builder: (context, state) =>
            CheckoutScreen(planCode: state.pathParameters['plan']!),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/start', builder: (context, state) => const StartScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/verify',
        builder: (context, state) =>
            VerifyScreen(args: state.extra as VerifyArgs?),
      ),
      GoRoute(
        path: '/listings/:id',
        builder: (context, state) => ListingDetailScreen(
          // Not a number gives id 0, which the API answers with 404
          id: int.tryParse(state.pathParameters['id']!) ?? 0,
        ),
      ),
      GoRoute(
        path: '/listings/:id/book',
        builder: (context, state) => BookingScreen(
          listingId: int.tryParse(state.pathParameters['id']!) ?? 0,
        ),
      ),
    ],
  );
});
