import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/locale_provider.dart';
import '../data/category.dart';
import '../data/category_repository.dart';

final categoriesProvider = FutureProvider<List<ListingCategory>>((ref) {
  // Names come in the app language, so load again when it changes
  ref.watch(localeProvider);
  return ref.watch(categoryRepositoryProvider).getCategories();
});

// Code of the selected category, null = All.
// Only the selection for now; the listing filter uses it later (T17).
final selectedCategoryProvider = NotifierProvider<SelectedCategory, String?>(
  SelectedCategory.new,
);

class SelectedCategory extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? code) => state = code;
}
