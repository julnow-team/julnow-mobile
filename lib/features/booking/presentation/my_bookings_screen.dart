import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../auth/presentation/session_provider.dart';
import 'booking_screen.dart';
import 'bookings_provider.dart';
import 'my_booking_card.dart';
import 'sign_in_view.dart';

// The Bookings tab
class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final token = session.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          t.booking,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: token != null
          ? _BookingList(key: ValueKey(token), session: token)
          // The saved token is still being read
          : session.isLoading
          ? const LoadingView()
          : const SignInView(),
    );
  }
}

class _BookingList extends ConsumerWidget {
  const _BookingList({super.key, required this.session});

  final String session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final provider = myBookingsProvider(session);
    final bookings = ref.watch(provider);
    final today = ref.watch(todayProvider);

    // A failed load is shown by the view itself, so errors are ignored here
    Future<void> refresh() async {
      ref.invalidate(todayProvider);
      await ref.refresh(provider.future).then((_) {}, onError: (_) {});
    }

    // The height of the floating bar
    final bottom = MediaQuery.paddingOf(context).bottom;
    Widget fill(Widget child) => SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: child,
      ),
    );

    return RefreshIndicator(
      onRefresh: refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          bookings.when(
            skipLoadingOnRefresh: !bookings.hasError,
            loading: () => fill(const LoadingView()),
            error: (error, stack) => fill(
              ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
            ),
            data: (data) {
              if (data.items.isEmpty) {
                return fill(EmptyView(message: t.bookingsEmpty));
              }
              return SliverPadding(
                padding: EdgeInsets.fromLTRB(6, 8, 6, 16 + bottom),
                sliver: SliverList.builder(
                  // One more row for the spinner or the next page error
                  itemCount: data.items.length + 1,
                  itemBuilder: (context, index) {
                    if (index < data.items.length) {
                      final booking = data.items[index];
                      return Padding(
                        key: ValueKey(booking.id),
                        padding: const EdgeInsets.only(bottom: 10),
                        child: MyBookingCard(
                          booking: booking,
                          today: today,
                          onTap: () => context.push('/bookings/${booking.id}'),
                        ),
                      );
                    }
                    if (data.moreError != null) {
                      return ErrorView(
                        error: data.moreError!,
                        compact: true,
                        onRetry: () => ref.read(provider.notifier).loadMore(),
                      );
                    }
                    if (!data.hasMore) return const SizedBox.shrink();
                    // The end is on screen. Load after this frame.
                    if (!data.loadingMore) {
                      Future.microtask(() {
                        if (context.mounted) {
                          ref.read(provider.notifier).loadMore();
                        }
                      });
                    }
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: LoadingView(),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
