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

  /// Log out button on Home
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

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

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @loginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get loginWelcome;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Login to your account!'**
  String get loginSubtitle;

  /// No description provided for @emailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Email or phone number'**
  String get emailOrPhone;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccount;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join JulNow and start your journey'**
  String get registerSubtitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @phoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone number (optional)'**
  String get phoneOptional;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get otpTitle;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a 6-digit code to'**
  String get otpSentTo;

  /// No description provided for @otpEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the code below to continue'**
  String get otpEnterCode;

  /// No description provided for @otpCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get otpCode;

  /// No description provided for @otpConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm OTP'**
  String get otpConfirm;

  /// No description provided for @otpResend.
  ///
  /// In en, this message translates to:
  /// **'Send code again'**
  String get otpResend;

  /// No description provided for @otpResendIn.
  ///
  /// In en, this message translates to:
  /// **'Send code again in {seconds}s'**
  String otpResendIn(int seconds);

  /// No description provided for @otpSent.
  ///
  /// In en, this message translates to:
  /// **'Code sent.'**
  String get otpSent;

  /// No description provided for @otpValidNote.
  ///
  /// In en, this message translates to:
  /// **'Your OTP is secure and valid for 5 minutes'**
  String get otpValidNote;

  /// No description provided for @registerAgain.
  ///
  /// In en, this message translates to:
  /// **'Register again'**
  String get registerAgain;

  /// No description provided for @errorRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get errorRequired;

  /// No description provided for @errorNameLength.
  ///
  /// In en, this message translates to:
  /// **'100 characters at most'**
  String get errorNameLength;

  /// No description provided for @errorEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get errorEmail;

  /// No description provided for @errorPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get errorPhone;

  /// No description provided for @errorPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get errorPasswordShort;

  /// No description provided for @errorPasswordLong.
  ///
  /// In en, this message translates to:
  /// **'Password is too long'**
  String get errorPasswordLong;

  /// No description provided for @errorPasswordMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get errorPasswordMatch;

  /// No description provided for @errorCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6 digits'**
  String get errorCode;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Check your details.'**
  String get errorValidation;

  /// No description provided for @errorLoginInvalid.
  ///
  /// In en, this message translates to:
  /// **'Wrong email, phone or password.'**
  String get errorLoginInvalid;

  /// No description provided for @errorEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Your email is not verified yet.'**
  String get errorEmailNotVerified;

  /// No description provided for @errorAccountSuspended.
  ///
  /// In en, this message translates to:
  /// **'Your account is suspended.'**
  String get errorAccountSuspended;

  /// No description provided for @errorAccountExpired.
  ///
  /// In en, this message translates to:
  /// **'Your account has expired.'**
  String get errorAccountExpired;

  /// No description provided for @errorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already used.'**
  String get errorEmailTaken;

  /// No description provided for @errorPhoneTaken.
  ///
  /// In en, this message translates to:
  /// **'This phone number is already used.'**
  String get errorPhoneTaken;

  /// No description provided for @errorOtpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Wrong code. Tries left: {attempts}'**
  String errorOtpInvalid(int attempts);

  /// No description provided for @errorOtpLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Get a new code.'**
  String get errorOtpLocked;

  /// No description provided for @errorOtpExpired.
  ///
  /// In en, this message translates to:
  /// **'The code has expired. Get a new code.'**
  String get errorOtpExpired;

  /// No description provided for @errorPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Please register again.'**
  String get errorPasswordChanged;

  /// No description provided for @errorResendTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Wait {seconds} seconds and try again.'**
  String errorResendTooSoon(int seconds);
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
