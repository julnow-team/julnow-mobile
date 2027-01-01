import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../auth/presentation/session_provider.dart';
import '../../booking/presentation/sign_in_view.dart';
import '../../category/presentation/categories_provider.dart';
import '../../listing/presentation/listing_card.dart';
import '../../listing/presentation/subcategory_chips.dart';
import 'saved_listings_provider.dart';
import 'wishlist_provider.dart';

// The Favorite tab
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final token = session.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          t.savedTitle,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: token != null
          ? _SavedList(key: ValueKey(token), session: token)
          // The saved token is still being read
          : session.isLoading
          ? const LoadingView()
          : SignInView(
              icon: CupertinoIcons.heart,
              title: t.signInWishlistTitle,
              hint: t.signInWishlistHint,
            ),
    );
  }
}

class _SavedList extends ConsumerStatefulWidget {
  const _SavedList({super.key, required this.session});

  final String session;

  @override
  ConsumerState<_SavedList> createState() => _SavedListState();
}

class _SavedListState extends ConsumerState<_SavedList> {
  String? _category; // code, null = All

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final provider = savedListingsProvider((
      session: widget.session,
      category: _category,
    ));
    final saved = ref.watch(provider);
    final removed = ref.watch(wishlistProvider.select((s) => s.removed));
    final categories = ref.watch(categoriesProvider).value ?? const [];

    // A failed load is shown by the view itself, so errors are ignored here
    Future<void> refresh() async {
      if (ref.read(categoriesProvider).hasError) {
        ref.invalidate(categoriesProvider);
      }
      await Future.wait([
        ref.read(wishlistProvider.notifier).load(),
        ref.refresh(provider.future).then((_) {}, onError: (_) {}),
      ]);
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            spacing: 11,
            children: [
              SubcategoryChip(
                label: t.categoryAll,
                selected: _category == null,
                onTap: () => setState(() => _category = null),
              ),
              for (final category in categories)
                SubcategoryChip(
                  label: category.name,
                  selected: _category == category.code,
                  onTap: () => setState(() => _category = category.code),
                ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: refresh,
            child: CustomScrollView(
              // Each tab starts at the top
              key: ValueKey(_category),
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                saved.when(
                  skipLoadingOnReload: true,
                  skipLoadingOnRefresh: !saved.hasError,
                  loading: () => fill(const LoadingView()),
                  error: (error, stack) => fill(
                    ErrorView(
                      error: error,
                      onRetry: () => ref.invalidate(provider),
                    ),
                  ),
                  data: (data) {
                    final items = [
                      for (final item in data.items)
                        if (!removed.contains(item.id)) item,
                    ];
                    if (items.isEmpty && !data.hasMore) {
                      return fill(EmptyView(message: t.wishlistEmpty));
                    }
                    return SliverPadding(
                      padding: EdgeInsets.fromLTRB(6, 8, 6, 16 + bottom),
                      sliver: SliverList.builder(
                        // One more row for the spinner or the next page error
                        itemCount: items.length + 1,
                        itemBuilder: (context, index) {
                          if (index < items.length) {
                            final listing = items[index];
                            return Padding(
                              key: ValueKey(listing.id),
                              padding: const EdgeInsets.only(bottom: 10),
                              child: ListingCard(
                                listing: listing,
                                onTap: () =>
                                    context.push('/listings/${listing.id}'),
                              ),
                            );
                          }
                          if (data.moreError != null) {
                            return ErrorView(
                              error: data.moreError!,
                              compact: true,
                              onRetry: () =>
                                  ref.read(provider.notifier).loadMore(),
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
          ),
        ),
      ],
    );
  }
}
