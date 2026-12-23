import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_km.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('km'),
  ];

  /// App name, same in every language
  ///
  /// In en, this message translates to:
  /// **'JulNow'**
  String get appTitle;

  /// Heading above the category list on Home
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// First card in the category row: no filter
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// Shown when the API returns no category
  ///
  /// In en, this message translates to:
  /// **'No categories yet.'**
  String get categoriesEmpty;

  /// Shown when there is no listing
  ///
  /// In en, this message translates to:
  /// **'No listings yet.'**
  String get listingsEmpty;

  /// Hint in the search box on Home
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// Tooltip of the button that empties the search box
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// Shown when the search finds nothing
  ///
  /// In en, this message translates to:
  /// **'Nothing found.'**
  String get searchEmpty;

  /// Log in button and Login screen title
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// Email field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Tooltip of the language button
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Retry button on an error
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// Shown when a list has no items
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get emptyList;

  /// No network, or the server can't be reached
  ///
  /// In en, this message translates to:
  /// **'Can\'t connect. Check your internet and try again.'**
  String get errorNetwork;

  /// API code UNAUTHORIZED (401)
  ///
  /// In en, this message translates to:
  /// **'Please log in again.'**
  String get errorUnauthorized;

  /// API code FORBIDDEN (403)
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to do this.'**
  String get errorForbidden;

  /// API code NOT_FOUND (404)
  ///
  /// In en, this message translates to:
  /// **'Not found.'**
  String get errorNotFound;

  /// API code INTERNAL_ERROR or SERVICE_UNAVAILABLE (5xx)
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again later.'**
  String get errorServer;

  /// Any other error
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// Under the price of a monthly listing
  ///
  /// In en, this message translates to:
  /// **'/month'**
  String get priceMonth;

  /// Under the price of a nightly listing
  ///
  /// In en, this message translates to:
  /// **'/night'**
  String get priceNight;

  /// Under the price of a daily listing
  ///
  /// In en, this message translates to:
  /// **'/day'**
  String get priceDay;

  /// Under the price of an hourly listing
  ///
  /// In en, this message translates to:
  /// **'/hour'**
  String get priceHour;

  /// Discount label when it is a fixed amount
  ///
  /// In en, this message translates to:
  /// **'{amount} off'**
  String discountAmount(String amount);

  /// Detail answer 404
  ///
  /// In en, this message translates to:
  /// **'This listing is no longer available.'**
  String get detailGone;

  /// Heading above the description
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get detailAbout;

  /// Heading of the details box
  ///
  /// In en, this message translates to:
  /// **'Key information'**
  String get detailInfo;

  /// Subcategory of the listing
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get infoType;

  /// Details row
  ///
  /// In en, this message translates to:
  /// **'Bedrooms'**
  String get infoBedrooms;

  /// Details row
  ///
  /// In en, this message translates to:
  /// **'Bathrooms'**
  String get infoBathrooms;

  /// Details row
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get infoSize;

  /// Details row
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get infoFloor;

  /// Details row: direction the home faces
  ///
  /// In en, this message translates to:
  /// **'Facing'**
  String get infoFacing;

  /// Details row
  ///
  /// In en, this message translates to:
  /// **'Bed type'**
  String get infoBedType;

  /// Details row
  ///
  /// In en, this message translates to:
  /// **'Furnished'**
  String get infoFurnished;

  /// Details row
  ///
  /// In en, this message translates to:
  /// **'Building age'**
  String get infoBuildingAge;

  /// Details row
  ///
  /// In en, this message translates to:
  /// **'Pet friendly'**
  String get infoPets;

  /// Details row
  ///
  /// In en, this message translates to:
  /// **'Max guests'**
  String get infoGuests;

  /// Details row of a vehicle
  ///
  /// In en, this message translates to:
  /// **'Spec'**
  String get infoSpec;

  /// API value FULL
  ///
  /// In en, this message translates to:
  /// **'Fully furnished'**
  String get furnishedFull;

  /// API value PARTLY
  ///
  /// In en, this message translates to:
  /// **'Partly furnished'**
  String get furnishedPartly;

  /// API value NONE
  ///
  /// In en, this message translates to:
  /// **'Not furnished'**
  String get furnishedNone;

  /// Yes or no value
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get answerYes;

  /// Yes or no value
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get answerNo;

  /// API value AVAILABLE
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get statusAvailable;

  /// API value OCCUPIED
  ///
  /// In en, this message translates to:
  /// **'Occupied'**
  String get statusOccupied;

  /// Bedrooms in the small box
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Bed} other{{count} Beds}}'**
  String bedCount(int count);

  /// Bathrooms in the small box
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Bath} other{{count} Baths}}'**
  String bathCount(int count);

  /// Building age
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String yearCount(int count);

  /// Make, model and year of a vehicle
  ///
  /// In en, this message translates to:
  /// **'Model: {model}'**
  String vehicleModel(String model);

  /// Tooltip of the eye button
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// Tooltip of the eye button
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// Bottom navigation
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom navigation: saved listings
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// Bottom navigation
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// Bottom navigation
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get navBookings;

  /// Bottom navigation
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'km'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'km':
      return AppLocalizationsKm();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
