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

  /// Button on the listing detail
  ///
  /// In en, this message translates to:
  /// **'Book now'**
  String get bookNow;

  /// Title of the booking screens
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get booking;

  /// Heading of the progress bar
  ///
  /// In en, this message translates to:
  /// **'Booking status'**
  String get bookingStatus;

  /// Progress bar step
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get bookingStepDates;

  /// Progress bar step
  ///
  /// In en, this message translates to:
  /// **'Guest info'**
  String get bookingStepGuest;

  /// Progress bar step
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get bookingStepConfirm;

  /// Progress bar step
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get bookingStepFinish;

  /// Start date of a nightly stay
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get checkIn;

  /// End date of a nightly stay
  ///
  /// In en, this message translates to:
  /// **'Check-out'**
  String get checkOut;

  /// Start date of a day or month booking
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// End date of a day or month booking
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// Row on the confirm step
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get dates;

  /// Counter of a monthly booking
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get months;

  /// Heading of the guest counters
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get guests;

  /// Guest counter
  ///
  /// In en, this message translates to:
  /// **'Adults'**
  String get adults;

  /// Guest counter
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get children;

  /// Limit of the listing
  ///
  /// In en, this message translates to:
  /// **'Up to {count} guests'**
  String maxGuestsNote(int count);

  /// Tooltip of the minus button
  ///
  /// In en, this message translates to:
  /// **'Less: {label}'**
  String decrease(String label);

  /// Tooltip of the plus button
  ///
  /// In en, this message translates to:
  /// **'More: {label}'**
  String increase(String label);

  /// Button to the next step
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Heading of the guest step
  ///
  /// In en, this message translates to:
  /// **'Guest information'**
  String get guestInfo;

  /// Under the heading
  ///
  /// In en, this message translates to:
  /// **'Fill in the details for your booking.'**
  String get guestInfoHint;

  /// Guest field
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get guestEmail;

  /// Guest field
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get guestPhone;

  /// Name is empty
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get guestNameRequired;

  /// Email is wrong
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email.'**
  String get guestEmailInvalid;

  /// Control character in a field
  ///
  /// In en, this message translates to:
  /// **'There is a wrong character.'**
  String get guestTextInvalid;

  /// Field is too long
  ///
  /// In en, this message translates to:
  /// **'At most {max} characters.'**
  String guestTooLong(int max);

  /// Heading of the price lines
  ///
  /// In en, this message translates to:
  /// **'Price breakdown'**
  String get priceBreakdown;

  /// Price line
  ///
  /// In en, this message translates to:
  /// **'Taxes & fees'**
  String get taxesFees;

  /// Price line
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// Price line
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// Heading on the confirm step
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// Payment method PAY_AT_PROPERTY
  ///
  /// In en, this message translates to:
  /// **'Pay at property'**
  String get payAtProperty;

  /// Under the payment method
  ///
  /// In en, this message translates to:
  /// **'You pay when you arrive.'**
  String get payAtPropertyHint;

  /// Button that sends the booking
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get confirmBooking;

  /// Title after booking
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed!'**
  String get bookingConfirmed;

  /// Under the title
  ///
  /// In en, this message translates to:
  /// **'Great choice! Your booking is all set.'**
  String get bookingConfirmedHint;

  /// Label of the booking code
  ///
  /// In en, this message translates to:
  /// **'Booking ID'**
  String get bookingId;

  /// Tooltip of the copy button
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// After copying the code
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// Button after booking
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// Length of a stay
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 night} other{{count} nights}}'**
  String nightCount(int count);

  /// Length of a booking
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String dayCount(int count);

  /// Length of a booking
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String monthCount(int count);

  /// Guests
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 adult} other{{count} adults}}'**
  String adultCount(int count);

  /// Guests
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 child} other{{count} children}}'**
  String childCount(int count);

  /// Timeout while booking
  ///
  /// In en, this message translates to:
  /// **'No answer from the server. You may already be booked, so check before you book again.'**
  String get bookingNoAnswer;

  /// API code VALIDATION_FAILED
  ///
  /// In en, this message translates to:
  /// **'Check your dates and details.'**
  String get bookingInvalid;

  /// API code PAYMENT_METHOD_NOT_SUPPORTED
  ///
  /// In en, this message translates to:
  /// **'This payment method is not supported yet.'**
  String get bookingPaymentNotSupported;

  /// API code PRICE_UNIT_NOT_SUPPORTED
  ///
  /// In en, this message translates to:
  /// **'Hourly listings can\'t be booked yet.'**
  String get bookingHourNotSupported;

  /// API code TOO_MANY_GUESTS
  ///
  /// In en, this message translates to:
  /// **'Too many guests for this listing.'**
  String get bookingTooManyGuests;

  /// API code FORBIDDEN, an admin
  ///
  /// In en, this message translates to:
  /// **'This account can\'t make bookings.'**
  String get bookingForbidden;

  /// API code CANNOT_BOOK_OWN_LISTING
  ///
  /// In en, this message translates to:
  /// **'You can\'t book your own listing.'**
  String get bookingOwnListing;

  /// API code LISTING_NOT_AVAILABLE
  ///
  /// In en, this message translates to:
  /// **'This listing can\'t be booked now.'**
  String get bookingListingNotAvailable;

  /// API code LISTING_OCCUPIED
  ///
  /// In en, this message translates to:
  /// **'This listing is occupied now.'**
  String get bookingOccupied;

  /// API code DATES_NOT_AVAILABLE
  ///
  /// In en, this message translates to:
  /// **'These dates are taken. Pick other dates.'**
  String get bookingDatesTaken;

  /// API code LISTING_SERVICE_UNAVAILABLE
  ///
  /// In en, this message translates to:
  /// **'Could not check the listing. Please try again.'**
  String get bookingServiceDown;

  /// Button to the Bookings tab
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get myBookings;

  /// Empty booking list
  ///
  /// In en, this message translates to:
  /// **'No bookings yet.'**
  String get bookingsEmpty;

  /// On a booking card
  ///
  /// In en, this message translates to:
  /// **'View detail'**
  String get viewDetail;

  /// Label of the booked listing
  ///
  /// In en, this message translates to:
  /// **'Listing'**
  String get listing;

  /// Status PENDING
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get bookingPending;

  /// Status CONFIRMED
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get bookingStatusConfirmed;

  /// Status CHECKED_IN
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get bookingCheckedIn;

  /// Status COMPLETED
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get bookingCompleted;

  /// Status CANCELLED
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get bookingCancelled;

  /// CONFIRMED but the end date has passed
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get bookingPast;

  /// Bookings tab as a guest
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your booking'**
  String get signInBookingTitle;

  /// Under the title
  ///
  /// In en, this message translates to:
  /// **'Your bookings show here after you log in.'**
  String get signInBookingHint;

  /// Tooltip of the account button on Home
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get accountMenu;

  /// Mode switch
  ///
  /// In en, this message translates to:
  /// **'Tenant'**
  String get modeTenant;

  /// Mode switch
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get modeOwner;

  /// Title of the confirm dialog
  ///
  /// In en, this message translates to:
  /// **'Become an owner?'**
  String get becomeOwnerTitle;

  /// Text of the confirm dialog
  ///
  /// In en, this message translates to:
  /// **'Your free trial starts now.'**
  String get becomeOwnerHint;

  /// Confirm button
  ///
  /// In en, this message translates to:
  /// **'Become an owner'**
  String get becomeOwner;

  /// Closes a dialog
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// API code ALREADY_OWNER
  ///
  /// In en, this message translates to:
  /// **'You are already an owner or had a trial. Log in again.'**
  String get alreadyOwner;

  /// Title of the owner listing screen
  ///
  /// In en, this message translates to:
  /// **'My Properties'**
  String get myProperties;

  /// My Properties without an owner login
  ///
  /// In en, this message translates to:
  /// **'Log in as an owner to see this.'**
  String get ownerOnly;

  /// Status PENDING_REVIEW
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get listingInReview;

  /// Status ACTIVE
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get listingLive;

  /// Status CHANGES_REQUESTED
  ///
  /// In en, this message translates to:
  /// **'Changes needed'**
  String get listingChanges;

  /// Status REJECTED
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get listingRejected;

  /// Status PAUSED
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get listingPaused;

  /// PAUSED by the system for late payment
  ///
  /// In en, this message translates to:
  /// **'Paused. Check your plan.'**
  String get pausedCheckPlan;

  /// Above the reason an admin wrote
  ///
  /// In en, this message translates to:
  /// **'Reason ({date})'**
  String moderationReason(String date);

  /// Button on My Properties
  ///
  /// In en, this message translates to:
  /// **'Add listing'**
  String get addListing;

  /// Title of the new listing form
  ///
  /// In en, this message translates to:
  /// **'Add new listing'**
  String get addListingTitle;

  /// Title of the edit form
  ///
  /// In en, this message translates to:
  /// **'Edit listing'**
  String get editListingTitle;

  /// Button on an own listing
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Above the subcategory chips
  ///
  /// In en, this message translates to:
  /// **'Property type'**
  String get propertyType;

  /// Heading of the form
  ///
  /// In en, this message translates to:
  /// **'Listing details'**
  String get listingDetails;

  /// Heading of the contact fields
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get listingContact;

  /// Form field
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// Form field
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// Form field
  ///
  /// In en, this message translates to:
  /// **'Price (USD)'**
  String get fieldPrice;

  /// Form field
  ///
  /// In en, this message translates to:
  /// **'Price per'**
  String get fieldPriceUnit;

  /// Form field
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get fieldDiscount;

  /// Form field
  ///
  /// In en, this message translates to:
  /// **'Size (m²)'**
  String get fieldSizeM2;

  /// Form field
  ///
  /// In en, this message translates to:
  /// **'Province'**
  String get fieldProvince;

  /// Form field
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get fieldArea;

  /// Form field
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get fieldAddress;

  /// Vehicle field
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get fieldMake;

  /// Vehicle field
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get fieldModel;

  /// Vehicle field
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get fieldYear;

  /// Contact field
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// Contact field
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get fieldPhone;

  /// Contact field
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get fieldTelegram;

  /// Empty choice in a dropdown
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// Sends a new listing
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// Saves an edited listing
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Sends a changed listing back to review
  ///
  /// In en, this message translates to:
  /// **'Send for review'**
  String get resubmit;

  /// Under the resubmit button
  ///
  /// In en, this message translates to:
  /// **'Save your changes first.'**
  String get saveFirst;

  /// Box that opens the gallery
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// Under Add photo
  ///
  /// In en, this message translates to:
  /// **'Upload up to 10 photos'**
  String get photoLimitHint;

  /// Label on the first photo
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get photoCover;

  /// Button on a photo
  ///
  /// In en, this message translates to:
  /// **'Use as cover'**
  String get photoSetCover;

  /// Button on a photo
  ///
  /// In en, this message translates to:
  /// **'Delete photo'**
  String get photoDelete;

  /// Confirm dialog
  ///
  /// In en, this message translates to:
  /// **'Delete this photo?'**
  String get deletePhotoTitle;

  /// API code PHOTO_TOO_LARGE
  ///
  /// In en, this message translates to:
  /// **'Photo is too large. 10 MB at most.'**
  String get photoTooLarge;

  /// API code PHOTO_TYPE_INVALID
  ///
  /// In en, this message translates to:
  /// **'Use a JPEG or PNG photo.'**
  String get photoWrongType;

  /// API code PHOTO_LIMIT
  ///
  /// In en, this message translates to:
  /// **'At most 10 photos.'**
  String get photoTooMany;

  /// Broken image
  ///
  /// In en, this message translates to:
  /// **'This photo can\'t be read.'**
  String get photoBroken;

  /// The gallery did not open
  ///
  /// In en, this message translates to:
  /// **'Can\'t open your photos.'**
  String get photoPickFailed;

  /// Camera button on the profile photo
  ///
  /// In en, this message translates to:
  /// **'Change profile photo'**
  String get changeProfilePhoto;

  /// Camera button on the cover
  ///
  /// In en, this message translates to:
  /// **'Change cover photo'**
  String get changeCoverPhoto;

  /// Opens the gallery
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get choosePhoto;

  /// Profile photo or cover
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// After create, a photo failed
  ///
  /// In en, this message translates to:
  /// **'Listing sent, but some photos did not upload. Try them again now.'**
  String get photosNotUploaded;

  /// Closes the screen
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// After create or resubmit
  ///
  /// In en, this message translates to:
  /// **'Sent. Waiting for review.'**
  String get listingSent;

  /// After saving
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get listingSaved;

  /// Leaving with unsaved changes
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardTitle;

  /// Confirm button
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// After a send with no answer
  ///
  /// In en, this message translates to:
  /// **'Send again?'**
  String get sendAgainTitle;

  /// Confirm button
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get sendAgain;

  /// Timeout while creating
  ///
  /// In en, this message translates to:
  /// **'No answer from the server. The listing may be saved, check My Properties before you send again.'**
  String get listingNoAnswer;

  /// API code VALIDATION_FAILED
  ///
  /// In en, this message translates to:
  /// **'The server did not accept the details. Check them and try again.'**
  String get listingInvalid;

  /// API code LISTING_NOT_FOUND
  ///
  /// In en, this message translates to:
  /// **'This listing was not found.'**
  String get listingNotFound;

  /// API code STATUS_INVALID
  ///
  /// In en, this message translates to:
  /// **'This listing can\'t be changed now.'**
  String get listingStatusInvalid;

  /// Above the button when a field is wrong
  ///
  /// In en, this message translates to:
  /// **'Check the marked fields.'**
  String get checkFields;

  /// Required field is empty
  ///
  /// In en, this message translates to:
  /// **'Fill in this field.'**
  String get fieldRequired;

  /// Wrong price, discount or size
  ///
  /// In en, this message translates to:
  /// **'Enter a number like 12 or 12.50.'**
  String get amountInvalid;

  /// Percent discount over 100
  ///
  /// In en, this message translates to:
  /// **'At most 100%.'**
  String get percentTooHigh;

  /// Size is 0
  ///
  /// In en, this message translates to:
  /// **'Must be more than 0.'**
  String get sizeTooSmall;

  /// No type or price unit
  ///
  /// In en, this message translates to:
  /// **'Choose one.'**
  String get chooseOne;

  /// Whole number out of range
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {min} to {max}.'**
  String numberRange(String min, String max);

  /// Settings tab and title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Under the name on Settings
  ///
  /// In en, this message translates to:
  /// **'View and manage your account'**
  String get viewAccount;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// Row that opens Edit profile
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get personalInfo;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferenceSection;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// Name of the mode in use, Settings and side menu
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// Same place as darkMode
  ///
  /// In en, this message translates to:
  /// **'Light mode'**
  String get lightMode;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// Profile field
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// After saving the profile
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get profileSaved;

  /// Location too long
  ///
  /// In en, this message translates to:
  /// **'150 characters at most'**
  String get errorLocationLength;

  /// Description too long
  ///
  /// In en, this message translates to:
  /// **'500 characters at most'**
  String get errorBioLength;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// Confirm title
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// Confirm text
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone. Your bookings stay, and owners still see your name, phone and email.'**
  String get deleteAccountHint;

  /// Confirm button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// After delete
  ///
  /// In en, this message translates to:
  /// **'Your account is deleted.'**
  String get accountDeleted;

  /// API code PASSWORD_INVALID
  ///
  /// In en, this message translates to:
  /// **'Wrong password.'**
  String get errorWrongPassword;

  /// API code OWNER_DELETE_NOT_ALLOWED
  ///
  /// In en, this message translates to:
  /// **'Owners can\'t delete yet. Contact JulNow.'**
  String get errorOwnerDelete;

  /// Title of the Favorite tab
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get savedTitle;

  /// Favorite tab as a guest
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your wishlist'**
  String get signInWishlistTitle;

  /// Under the title
  ///
  /// In en, this message translates to:
  /// **'Save the places you love and find them here anytime.'**
  String get signInWishlistHint;

  /// Empty Favorite list
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet.'**
  String get wishlistEmpty;

  /// Tooltip of the empty heart
  ///
  /// In en, this message translates to:
  /// **'Save to Favorite'**
  String get wishlistAdd;

  /// Tooltip of the full heart
  ///
  /// In en, this message translates to:
  /// **'Remove from Favorite'**
  String get wishlistRemove;

  /// Settings button
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Business'**
  String get upgradeToBusiness;

  /// Settings row and screen title
  ///
  /// In en, this message translates to:
  /// **'Payment methods'**
  String get paymentMethods;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get plansTitle;

  /// Plans as a guest
  ///
  /// In en, this message translates to:
  /// **'Sign in to see the plans'**
  String get signInPlansTitle;

  /// Under the title
  ///
  /// In en, this message translates to:
  /// **'Publish your places and vehicles on JulNow.'**
  String get signInPlansHint;

  /// After the trial price
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String trialLength(int days);

  /// Plan feature
  ///
  /// In en, this message translates to:
  /// **'Up to {count} active listings'**
  String planListings(int count);

  /// Only on the Trial card
  ///
  /// In en, this message translates to:
  /// **'{days}-day free trial'**
  String planTrialFree(int days);

  /// Trial feature
  ///
  /// In en, this message translates to:
  /// **'No card needed to start'**
  String get planNoCardNeeded;

  /// Trial feature
  ///
  /// In en, this message translates to:
  /// **'If you save a card, Starter is charged to the default card when the trial ends.'**
  String get planTrialThenStarter;

  /// On top of the plans, tenant
  ///
  /// In en, this message translates to:
  /// **'For Starter or Pro you first become an owner and the free trial starts. Then you pay. The trial days left are kept.'**
  String get planTenantPaidHint;

  /// Plans and checkout
  ///
  /// In en, this message translates to:
  /// **'The trial days that are left are kept.'**
  String get planDaysKept;

  /// On top of the plans
  ///
  /// In en, this message translates to:
  /// **'You have a paid plan. It can\'t be changed now.'**
  String get planNoChange;

  /// Badge
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get currentPlan;

  /// Badge of Pro
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommended;

  /// Button of the Trial card
  ///
  /// In en, this message translates to:
  /// **'Start free trial'**
  String get startTrial;

  /// Button of Starter and Pro
  ///
  /// In en, this message translates to:
  /// **'Choose plan'**
  String get choosePlan;

  /// Confirm dialog before paying
  ///
  /// In en, this message translates to:
  /// **'Your free trial starts now. Then you pay for {plan}. The trial days left are kept.'**
  String becomeOwnerPayHint(String plan);

  /// Status badge
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get planTrialRunning;

  /// Status badge
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get planActive;

  /// Status badge
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get planEnded;

  /// Status card
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String daysLeft(int count);

  /// Status card
  ///
  /// In en, this message translates to:
  /// **'Listings used: {used} / {limit}'**
  String listingsUsed(int used, int limit);

  /// Status card
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String planEndsOn(String date);

  /// Status card, a paid plan
  ///
  /// In en, this message translates to:
  /// **'Renews {date}'**
  String planRenewsOn(String date);

  /// Status badge
  ///
  /// In en, this message translates to:
  /// **'Payment late'**
  String get planLate;

  /// Late banner on the status card
  ///
  /// In en, this message translates to:
  /// **'Your plan is not paid. Pay before {date}, or your listings are paused.'**
  String planLateHint(String date);

  /// Button of a late plan
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get payNow;

  /// Status card
  ///
  /// In en, this message translates to:
  /// **'Cancelled. The plan stays until {date} and is not renewed.'**
  String planCancelledHint(String date);

  /// Status card and confirm dialog
  ///
  /// In en, this message translates to:
  /// **'Cancel plan'**
  String get cancelPlan;

  /// Takes the cancel back
  ///
  /// In en, this message translates to:
  /// **'Keep renewing'**
  String get resumePlan;

  /// Confirm dialog
  ///
  /// In en, this message translates to:
  /// **'Cancel this plan?'**
  String get cancelPlanTitle;

  /// Confirm dialog
  ///
  /// In en, this message translates to:
  /// **'You keep the plan until {date}. Then your listings are paused. No card is charged.'**
  String cancelPlanHint(String date);

  /// Confirm dialog, no
  ///
  /// In en, this message translates to:
  /// **'Keep plan'**
  String get keepPlan;

  /// API code PLAN_TOO_LOW
  ///
  /// In en, this message translates to:
  /// **'Your plan is late. Pay for the same plan or a higher one.'**
  String get errorPlanTooLow;

  /// API code SUBSCRIPTION_NOT_RUNNING
  ///
  /// In en, this message translates to:
  /// **'This plan is not running, so it can\'t be changed.'**
  String get errorPlanNotRunning;

  /// Button to the plans
  ///
  /// In en, this message translates to:
  /// **'See plans'**
  String get seePlans;

  /// Status card
  ///
  /// In en, this message translates to:
  /// **'No running plan. Choose a plan to publish listings.'**
  String get noRunningPlan;

  /// Status card
  ///
  /// In en, this message translates to:
  /// **'You reached your listing limit.'**
  String get limitReached;

  /// API code PLAN_REQUIRED
  ///
  /// In en, this message translates to:
  /// **'You need a running plan to publish. Choose a plan.'**
  String get errorPlanRequired;

  /// API code LISTING_LIMIT
  ///
  /// In en, this message translates to:
  /// **'Your plan\'s listing limit is reached.'**
  String get errorListingLimit;

  /// API code AUTH_SERVICE_UNAVAILABLE
  ///
  /// In en, this message translates to:
  /// **'We can\'t check your plan now. Try again later.'**
  String get errorTryLater;

  /// Note on payment screens
  ///
  /// In en, this message translates to:
  /// **'Test mode'**
  String get testMode;

  /// Under Test mode
  ///
  /// In en, this message translates to:
  /// **'Test cards only, no real money.\n4242 4242 4242 4242: works\n4000 0000 0000 0002: declined\n4000 0000 0000 9995: not enough money'**
  String get testModeHint;

  /// Empty card list
  ///
  /// In en, this message translates to:
  /// **'No saved cards.'**
  String get noCards;

  /// Under a card
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultCard;

  /// Card menu
  ///
  /// In en, this message translates to:
  /// **'Set as default'**
  String get setDefault;

  /// Menu tooltip
  ///
  /// In en, this message translates to:
  /// **'Card options'**
  String get cardOptions;

  /// Confirm title
  ///
  /// In en, this message translates to:
  /// **'Delete this card?'**
  String get deleteCardTitle;

  /// Form title
  ///
  /// In en, this message translates to:
  /// **'Card details'**
  String get cardDetail;

  /// Form field
  ///
  /// In en, this message translates to:
  /// **'Card number'**
  String get cardNumber;

  /// Form field
  ///
  /// In en, this message translates to:
  /// **'Expiry (MM/YY)'**
  String get cardExpiry;

  /// Form field
  ///
  /// In en, this message translates to:
  /// **'CVV'**
  String get cardCvv;

  /// Under the card form
  ///
  /// In en, this message translates to:
  /// **'Adding a card does not charge it. The default card is charged when your trial or paid period ends.'**
  String get cardChargeHint;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Add card'**
  String get addCard;

  /// After adding
  ///
  /// In en, this message translates to:
  /// **'Card saved'**
  String get cardSaved;

  /// Wrong card number
  ///
  /// In en, this message translates to:
  /// **'Enter the 16 digits of the card'**
  String get errorCardNumber;

  /// Wrong expiry
  ///
  /// In en, this message translates to:
  /// **'Use MM/YY'**
  String get errorCardExpiryFormat;

  /// Wrong CVV
  ///
  /// In en, this message translates to:
  /// **'Enter 3 digits'**
  String get errorCardCvv;

  /// API code TEST_CARD_ONLY
  ///
  /// In en, this message translates to:
  /// **'Only the test cards work here.'**
  String get errorTestCardOnly;

  /// API code CARD_EXPIRED
  ///
  /// In en, this message translates to:
  /// **'This card is expired.'**
  String get errorCardExpired;

  /// API code PAYMENT_METHOD_EXISTS
  ///
  /// In en, this message translates to:
  /// **'You already saved this card.'**
  String get errorCardExists;

  /// API code PAYMENT_METHOD_LIMIT
  ///
  /// In en, this message translates to:
  /// **'You can save 5 cards at most.'**
  String get errorCardLimit;

  /// API code PAYMENT_METHOD_NOT_FOUND
  ///
  /// In en, this message translates to:
  /// **'This card is gone. Pick another one.'**
  String get errorCardGone;

  /// Screen title and button
  ///
  /// In en, this message translates to:
  /// **'Confirm & Pay'**
  String get checkoutTitle;

  /// Invoice line
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get checkoutPeriod;

  /// Link under the cards
  ///
  /// In en, this message translates to:
  /// **'Add or manage cards'**
  String get addOrChangeCard;

  /// API code CARD_DECLINED
  ///
  /// In en, this message translates to:
  /// **'The card was declined. Try again or use another card.'**
  String get errorCardDeclined;

  /// API code INSUFFICIENT_FUNDS
  ///
  /// In en, this message translates to:
  /// **'Not enough money on the card. Try again or use another card.'**
  String get errorInsufficientFunds;

  /// API code INVOICE_NOT_PAYABLE
  ///
  /// In en, this message translates to:
  /// **'The invoice changed. Check it and try again.'**
  String get errorInvoiceChanged;

  /// API code ALREADY_SUBSCRIBED
  ///
  /// In en, this message translates to:
  /// **'You already have a paid plan. It can\'t be changed now.'**
  String get errorAlreadySubscribed;

  /// Result title
  ///
  /// In en, this message translates to:
  /// **'Payment successful'**
  String get paymentDone;

  /// Result text
  ///
  /// In en, this message translates to:
  /// **'{plan} is active until {date}.'**
  String paymentDoneHint(String plan, String date);

  /// Title of a feature that is not built yet
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonTitle;

  /// Line under Coming soon
  ///
  /// In en, this message translates to:
  /// **'This feature is still in development. It will be available in the next version.'**
  String get comingSoonText;

  /// Bell on Home and row in Settings
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// Button next to the search box
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// Three dots on the listing detail
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// Listing menu
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// Listing menu
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// Listing menu
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// Listing detail tab
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabOverview;

  /// Listing detail tab
  ///
  /// In en, this message translates to:
  /// **'Amenities'**
  String get tabAmenities;

  /// Listing detail tab
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get tabReviews;

  /// Button next to the owner
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// Group in Settings
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportSection;

  /// Row in Settings
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get helpCenter;

  /// Row in Settings
  ///
  /// In en, this message translates to:
  /// **'Terms & Privacy'**
  String get termsPrivacy;

  /// Owner bottom nav
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get ownerDashboard;

  /// Owner bottom nav
  ///
  /// In en, this message translates to:
  /// **'Tenant Roster'**
  String get tenantRoster;

  /// Link on Login
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// Above the two links on Register
  ///
  /// In en, this message translates to:
  /// **'By registering you agree to our'**
  String get agreeTerms;

  /// Link on Register
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get termsOfService;

  /// Link on Register
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// Link on the OTP screen
  ///
  /// In en, this message translates to:
  /// **'Need help?'**
  String get needHelp;

  /// Payment method of a booking
  ///
  /// In en, this message translates to:
  /// **'Credit/Debit card'**
  String get cardPayment;

  /// Button of a booking
  ///
  /// In en, this message translates to:
  /// **'Download receipt'**
  String get downloadReceipt;

  /// Home header, above the picked province
  ///
  /// In en, this message translates to:
  /// **'Current Location'**
  String get currentLocation;

  /// Home header
  ///
  /// In en, this message translates to:
  /// **'{province}, Cambodia'**
  String provinceCambodia(String province);

  /// Title of the province list
  ///
  /// In en, this message translates to:
  /// **'Choose a province'**
  String get chooseProvince;

  /// Home title, when the API sends featured listings
  ///
  /// In en, this message translates to:
  /// **'Featured properties'**
  String get featuredProperties;

  /// Home title, when nothing is featured
  ///
  /// In en, this message translates to:
  /// **'Newest properties'**
  String get newestProperties;

  /// Home title
  ///
  /// In en, this message translates to:
  /// **'Near You'**
  String get nearYou;

  /// Under Near You
  ///
  /// In en, this message translates to:
  /// **'No listings in {province} yet.'**
  String nearYouEmpty(String province);

  /// Row of the side menu
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;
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
