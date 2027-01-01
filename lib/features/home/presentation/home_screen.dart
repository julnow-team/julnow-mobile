import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/coming_soon.dart';
import '../../../core/widgets/language_button.dart';
import '../../auth/presentation/session_provider.dart';
import '../../category/presentation/categories_provider.dart';
import '../../category/presentation/category_list.dart';
import '../../listing/presentation/listing_list.dart';
import '../../listing/presentation/listing_sections.dart';
import '../../listing/presentation/listings_provider.dart';
import '../../listing/presentation/search_field.dart';
import '../../listing/presentation/subcategory_chips.dart';
import '../../profile/presentation/profile_avatar.dart';
import '../../profile/presentation/profile_provider.dart';
import 'location_button.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider).value;
    final selected = ref.watch(selectedCategoryProvider);
    final category = ref
        .watch(categoriesProvider)
        .value
        ?.where((c) => c.code == selected)
        .firstOrNull;
    final query = (
      category: selected,
      subcategory: ref.watch(selectedSubcategoryProvider),
      q: ref.watch(searchTextProvider),
    );
    // Sections only when nothing is filtered or searched
    final showSections = selected == null && query.q == null;

    // A failed load is shown by the view itself, so errors are ignored here
    Future<void> refresh() async {
      ref.invalidate(categoriesProvider);
      if (session != null) ref.invalidate(profileProvider(session));
      final Future<Object> reload = showSections
          ? ref.refresh(homeSectionsProvider.future)
          : ref.refresh(listingFeedProvider(query).future);
      await reload.then((_) {}, onError: (_) {});
    }

    return Scaffold(
      appBar: AppBar(
        // Opens the drawer of the tab shell
        leading: session != null
            ? IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                tooltip: t.accountMenu,
                icon: ProfileAvatar(
                  url: ref.watch(profileProvider(session)).value?.avatarUrl,
                  radius: 17,
                ),
              )
            : null,
        titleSpacing: session != null ? 0 : 6,
        centerTitle: false,
        title: const LocationButton(),
        actions: [
          // Logged in: Language is in the side menu, Log out too
          if (session == null) ...[
            TextButton(
              onPressed: () => context.push('/login'),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.accent,
              ),
              child: Text(t.logIn),
            ),
            const LanguageButton(),
          ],
          IconButton(
            onPressed: () => showComingSoon(context, icon: CupertinoIcons.bell),
            tooltip: t.notifications,
            icon: const Icon(CupertinoIcons.bell),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(6, 4, 6, 12),
              sliver: SliverList.list(
                children: [
                  // The button gets the height of the search box
                  const IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: SearchField()),
                        SizedBox(width: 8),
                        _FilterButton(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    t.categoriesTitle,
                    style: TextStyle(
                      color: context.colors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const CategoryList(),
                ],
              ),
            ),
            if (category != null && category.subcategories.isNotEmpty)
              SliverToBoxAdapter(child: SubcategoryChips(category: category)),
            if (showSections)
              const ListingSections()
            else
              ListingList(query: query),
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: 16 + MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton();

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () =>
          showComingSoon(context, icon: CupertinoIcons.slider_horizontal_3),
      icon: const Icon(CupertinoIcons.slider_horizontal_3, size: 18),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(AppLocalizations.of(context).filter),
          const Icon(CupertinoIcons.chevron_down, size: 16),
        ],
      ),
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.standard,
        foregroundColor: context.colors.textMuted,
        backgroundColor: context.colors.searchField,
        textStyle: const TextStyle(fontFamily: 'Kantumruy Pro', fontSize: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
