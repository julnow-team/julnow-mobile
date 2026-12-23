import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/verify_screen.dart';
import '../../features/booking/presentation/booking_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/listing/presentation/listing_detail_screen.dart';
import '../../features/onboarding/presentation/start_screen.dart';
import '../l10n/locale_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Get Started shows on the first start only
  final seen = ref.read(prefsProvider).getBool(startSeenKey) ?? false;

  return GoRouter(
    initialLocation: seen ? '/' : '/start',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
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
