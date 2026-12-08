import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../data/category.dart';
import 'categories_provider.dart';
import 'category_card.dart';

// One horizontal row of category cards: "All" first, then the API list.
class CategoryList extends ConsumerWidget {
  const CategoryList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);

    final row = categories.when(
      // Keep the old cards while a new language loads
      skipLoadingOnReload: true,
      // Pull to refresh keeps the cards, Try again after an error shows loading
      skipLoadingOnRefresh: !categories.hasError,
      loading: () => const LoadingView(),
      error: (error, stack) => ErrorView(
        error: error,
        compact: true,
        onRetry: () => ref.invalidate(categoriesProvider),
      ),
      data: (items) => items.isEmpty
          ? EmptyView(
              message: AppLocalizations.of(context).categoriesEmpty,
              compact: true,
            )
          : _CardRow(items: items),
    );

    // The row is horizontal, so a vertical list around it makes pull to refresh work.
    // Every state has the card height, so the screen does not jump.
    return RefreshIndicator(
      // A failed refresh is shown by ErrorView, so the error is ignored here
      onRefresh: () =>
          ref.refresh(categoriesProvider.future).then((_) {}, onError: (_) {}),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [SizedBox(height: categoryCardHeight, child: row)],
      ),
    );
  }
}

class _CardRow extends ConsumerWidget {
  const _CardRow({required this.items});

  final List<ListingCategory> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedCategoryProvider);
    final select = ref.read(selectedCategoryProvider.notifier).select;

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: items.length + 1,
      separatorBuilder: (context, index) => const SizedBox(width: 16),
      itemBuilder: (context, index) {
        if (index == 0) {
          return AllCategoriesCard(
            selected: selected == null,
            onTap: () => select(null),
          );
        }
        final category = items[index - 1];
        return CategoryCard(
          category: category,
          selected: selected == category.code,
          onTap: () => select(category.code),
        );
      },
    );
  }
}
