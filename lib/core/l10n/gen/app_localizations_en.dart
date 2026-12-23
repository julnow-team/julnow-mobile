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
  String get detailGone => 'This listing is no longer available.';

  @override
  String get detailAbout => 'About';

  @override
  String get detailInfo => 'Key information';

  @override
  String get infoType => 'Type';

  @override
  String get infoBedrooms => 'Bedrooms';

  @override
  String get infoBathrooms => 'Bathrooms';

  @override
  String get infoSize => 'Size';

  @override
  String get infoFloor => 'Floor';

  @override
  String get infoFacing => 'Facing';

  @override
  String get infoBedType => 'Bed type';

  @override
  String get infoFurnished => 'Furnished';

  @override
  String get infoBuildingAge => 'Building age';

  @override
  String get infoPets => 'Pet friendly';

  @override
  String get infoGuests => 'Max guests';

  @override
  String get infoSpec => 'Spec';

  @override
  String get furnishedFull => 'Fully furnished';

  @override
  String get furnishedPartly => 'Partly furnished';

  @override
  String get furnishedNone => 'Not furnished';

  @override
  String get answerYes => 'Yes';

  @override
  String get answerNo => 'No';

  @override
  String get statusAvailable => 'Available';

  @override
  String get statusOccupied => 'Occupied';

  @override
  String bedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Beds',
      one: '1 Bed',
    );
    return '$_temp0';
  }

  @override
  String bathCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Baths',
      one: '1 Bath',
    );
    return '$_temp0';
  }

  @override
  String yearCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String vehicleModel(String model) {
    return 'Model: $model';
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
