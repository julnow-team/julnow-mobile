import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/booking/presentation/booking_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/listing/presentation/listing_detail_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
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
