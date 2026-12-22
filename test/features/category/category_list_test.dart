import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/network/api_exception.dart';
import 'package:julnow_mobile/core/widgets/empty_view.dart';
import 'package:julnow_mobile/core/widgets/error_view.dart';
import 'package:julnow_mobile/core/widgets/loading_view.dart';
import 'package:julnow_mobile/features/category/data/category.dart';
import 'package:julnow_mobile/features/category/data/category_repository.dart';
import 'package:julnow_mobile/features/category/presentation/category_card.dart';
import 'package:julnow_mobile/features/category/presentation/category_list.dart';

import '../../helpers/test_app.dart';

// Returns the answers one by one, one per call
class FakeCategoryRepository implements CategoryRepository {
  FakeCategoryRepository(this.answers);

  final List<Future<List<ListingCategory>> Function()> answers;
  int calls = 0;

  @override
  Future<List<ListingCategory>> getCategories() => answers[calls++]();
}

const rental = ListingCategory(
  code: 'RENTAL',
  name: 'Rental',
  imageUrl: null,
  subcategories: [
    Subcategory(code: 'ROOM', name: 'Room', defaultPriceUnit: 'MONTH'),
    Subcategory(code: 'CONDO', name: 'Condo', defaultPriceUnit: 'MONTH'),
  ],
);

const boat = ListingCategory(
  code: 'BOAT',
  name: 'Boat',
  imageUrl: null,
  subcategories: [],
);

Future<void> pumpList(WidgetTester tester, FakeCategoryRepository repository) {
  return pumpTestApp(
    tester,
    const CategoryList(),
    overrides: [categoryRepositoryProvider.overrideWithValue(repository)],
  );
}

void main() {
  testWidgets('loading', (tester) async {
    final never = Completer<List<ListingCategory>>();
    await pumpList(tester, FakeCategoryRepository([() => never.future]));

    expect(find.byType(LoadingView), findsOneWidget);
  });

  testWidgets('data: All first and selected, then the API cards', (
    tester,
  ) async {
    await pumpList(
      tester,
      FakeCategoryRepository([
        () async => [rental, boat],
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AllCategoriesCard), findsOneWidget);
    expect(find.byType(CategoryCard), findsNWidgets(2));
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Rental'), findsOneWidget);
    expect(find.text('Room · Condo'), findsOneWidget);
    // A code the app does not know still gets a card
    expect(find.text('Boat'), findsOneWidget);
    expect(
      tester.widget<AllCategoriesCard>(find.byType(AllCategoriesCard)).selected,
      isTrue,
    );
  });

  testWidgets('tap a card selects it, tap All selects All again', (
    tester,
  ) async {
    await pumpList(
      tester,
      FakeCategoryRepository([
        () async => [rental, boat],
      ]),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rental'));
    await tester.pump();

    CategoryCard card(String name) =>
        tester.widget<CategoryCard>(find.widgetWithText(CategoryCard, name));
    expect(card('Rental').selected, isTrue);
    expect(card('Boat').selected, isFalse);
    expect(
      tester.widget<AllCategoriesCard>(find.byType(AllCategoriesCard)).selected,
      isFalse,
    );

    await tester.tap(find.text('All'));
    await tester.pump();

    expect(card('Rental').selected, isFalse);
    expect(
      tester.widget<AllCategoriesCard>(find.byType(AllCategoriesCard)).selected,
      isTrue,
    );
  });

  testWidgets('empty', (tester) async {
    await pumpList(tester, FakeCategoryRepository([() async => []]));
    await tester.pumpAndSettle();

    expect(find.byType(EmptyView), findsOneWidget);
    expect(find.text('No categories yet.'), findsOneWidget);
  });

  testWidgets('error, then Try again loads the list', (tester) async {
    final repository = FakeCategoryRepository([
      () async => throw const ApiException(code: ApiException.networkError),
      () async => [rental],
    ]);
    await pumpList(tester, repository);
    await tester.pumpAndSettle();

    expect(find.byType(ErrorView), findsOneWidget);
    expect(
      find.text("Can't connect. Check your internet and try again."),
      findsOneWidget,
    );

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
    expect(find.text('Rental'), findsOneWidget);
  });
}
