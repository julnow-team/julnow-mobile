// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'JulNow';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoryAll => 'All';

  @override
  String get categoriesEmpty => 'No categories yet.';

  @override
  String get listingsEmpty => 'No listings yet.';

  @override
  String get searchHint => 'Search';

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchEmpty => 'Nothing found.';

  @override
  String get logIn => 'Log in';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get language => 'Language';

  @override
  String get tryAgain => 'Try again';

  @override
  String get emptyList => 'Nothing here yet.';

  @override
  String get errorNetwork =>
      'Can\'t connect. Check your internet and try again.';

  @override
  String get errorUnauthorized => 'Please log in again.';

  @override
  String get errorForbidden => 'You are not allowed to do this.';

  @override
  String get errorNotFound => 'Not found.';

  @override
  String get errorServer => 'Something went wrong. Please try again later.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get priceMonth => '/month';

  @override
  String get priceNight => '/night';

  @override
  String get priceDay => '/day';

  @override
  String get priceHour => '/hour';

  @override
  String discountAmount(String amount) {
    return '$amount off';
  }

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get navHome => 'Home';

  @override
  String get navSaved => 'Saved';

  @override
  String get navChat => 'Chat';

  @override
  String get navBookings => 'Bookings';

  @override
  String get navProfile => 'Profile';
}
