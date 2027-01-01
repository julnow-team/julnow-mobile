import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/coming_soon.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../auth/presentation/session_provider.dart';
import '../../plan/presentation/plan_providers.dart';
import '../../plan/presentation/plan_status_card.dart';
import 'account_drawer.dart';
import 'listing_status_text.dart';
import 'my_listings_provider.dart';
import 'my_property_card.dart';
import 'owner_mode_provider.dart';

// First screen of owner mode
class MyPropertiesScreen extends ConsumerWidget {
  const MyPropertiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final token = session.value;
    final isOwner = ref.watch(isOwnerProvider);

    return Scaffold(
      extendBody: true,
      drawer: const AccountDrawer(),
      appBar: AppBar(
        title: Text(
          t.myProperties,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: token != null && isOwner
          ? _PropertyList(key: ValueKey(token), session: token)
          // The saved token is still being read
          : session.isLoading
          ? const LoadingView()
          : NotOwnerView(loggedIn: token != null),
      bottomNavigationBar: token != null && isOwner
          ? OwnerBottomNav(onTap: (tab) => _openTab(context, tab))
          : null,
    );
  }

  void _openTab(BuildContext context, OwnerTab tab) {
    switch (tab) {
      case OwnerTab.dashboard:
        showComingSoon(context, icon: CupertinoIcons.chart_bar_square);
      case OwnerTab.properties:
        break; // already here
      case OwnerTab.add:
        context.push('/my-properties/new');
      case OwnerTab.tenants:
        showComingSoon(context, icon: CupertinoIcons.person_2);
      case OwnerTab.settings:
        context.push('/owner-settings');
    }
  }
}

// The session ended, or another user logged in
class NotOwnerView extends ConsumerWidget {
  const NotOwnerView({super.key, required this.loggedIn});

  final bool loggedIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Text(t.ownerOnly, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            if (!loggedIn)
              AppButton(
                label: t.logIn,
                onPressed: () => context.push('/login'),
              ),
            TextButton(
              onPressed: () {
                ref.read(ownerModeProvider.notifier).set(false);
                context.go('/');
              },
              style: TextButton.styleFrom(
                foregroundColor: context.colors.accent,
              ),
              child: Text(t.backToHome),
            ),
          ],
        ),
      ),
    );
  }
}

class _PropertyList extends ConsumerStatefulWidget {
  const _PropertyList({super.key, required this.session});

  final String session;

  @override
  ConsumerState<_PropertyList> createState() => _PropertyListState();
}

class _PropertyListState extends ConsumerState<_PropertyList> {
  String? _status; // null = all

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final provider = myListingsProvider((
      session: widget.session,
      status: _status,
    ));
    final listings = ref.watch(provider);

    // A failed load is shown by the view itself, so errors are ignored here
    Future<void> refresh() async {
      ref.invalidate(subscriptionProvider(widget.session));
      ref.invalidate(activeCountProvider(widget.session));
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

    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FilledButton.icon(
                  onPressed: () => context.push('/my-properties/new'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                  icon: const Icon(CupertinoIcons.plus),
                  label: Text(t.addListing),
                ),
                const SizedBox(height: 8),
                _StatusFilter(
                  selected: _status,
                  onSelected: (status) => setState(() => _status = status),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: refresh,
            child: CustomScrollView(
              // A new filter starts at the top
              key: ValueKey(_status),
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
                  sliver: SliverToBoxAdapter(
                    child: PlanStatusCard(session: widget.session),
                  ),
                ),
                listings.when(
                  skipLoadingOnRefresh: !listings.hasError,
                  loading: () => fill(const LoadingView()),
                  error: (error, stack) => fill(
                    ErrorView(
                      error: error,
                      onRetry: () => ref.invalidate(provider),
                    ),
                  ),
                  data: (data) {
                    if (data.items.isEmpty) {
                      return fill(
                        EmptyView(
                          message: _status == null
                              ? t.listingsEmpty
                              : t.searchEmpty,
                        ),
                      );
                    }
                    return SliverPadding(
                      padding: EdgeInsets.fromLTRB(6, 8, 6, 16 + bottom),
                      sliver: SliverList.builder(
                        // One more row for the spinner or the next page error
                        itemCount: data.items.length + 1,
                        itemBuilder: (context, index) {
                          if (index < data.items.length) {
                            final item = data.items[index];
                            return Padding(
                              key: ValueKey(item.id),
                              padding: const EdgeInsets.only(bottom: 10),
                              child: MyPropertyCard(
                                item: item,
                                onEdit: () => context.push(
                                  '/my-properties/${item.id}/edit',
                                ),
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

// The "All" dropdown from Figma
class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.selected, required this.onSelected});

  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    String label(String status) =>
        status.isEmpty ? t.categoryAll : listingStatusText(t, status);

    // The menu can't return null, so '' is All
    return PopupMenuButton<String>(
      initialValue: selected ?? '',
      onSelected: (value) => onSelected(value.isEmpty ? null : value),
      itemBuilder: (context) => [
        for (final status in ['', ...listingStatuses])
          PopupMenuItem(value: status, child: Text(label(status))),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label(selected ?? ''),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const Icon(CupertinoIcons.chevron_down),
          ],
        ),
      ),
    );
  }
}
