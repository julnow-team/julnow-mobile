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
  String get logOut => 'Log out';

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

  @override
  String get getStarted => 'Get Started';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get loginWelcome => 'Welcome back!';

  @override
  String get loginSubtitle => 'Login to your account!';

  @override
  String get emailOrPhone => 'Email or phone number';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get register => 'Register';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSubtitle => 'Join JulNow and start your journey';

  @override
  String get fullName => 'Full name';

  @override
  String get phoneOptional => 'Phone number (optional)';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get otpTitle => 'Enter OTP';

  @override
  String get otpSentTo => 'We\'ve sent a 6-digit code to';

  @override
  String get otpEnterCode => 'Enter the code below to continue';

  @override
  String get otpCode => '6-digit code';

  @override
  String get otpConfirm => 'Confirm OTP';

  @override
  String get otpResend => 'Send code again';

  @override
  String otpResendIn(int seconds) {
    return 'Send code again in ${seconds}s';
  }

  @override
  String get otpSent => 'Code sent.';

  @override
  String get otpValidNote => 'Your OTP is secure and valid for 5 minutes';

  @override
  String get registerAgain => 'Register again';

  @override
  String get errorRequired => 'Required';

  @override
  String get errorNameLength => '100 characters at most';

  @override
  String get errorEmail => 'Enter a valid email';

  @override
  String get errorPhone => 'Enter a valid phone number';

  @override
  String get errorPasswordShort => 'At least 8 characters';

  @override
  String get errorPasswordLong => 'Password is too long';

  @override
  String get errorPasswordMatch => 'Passwords do not match';

  @override
  String get errorCode => 'Enter the 6 digits';

  @override
  String get errorValidation => 'Check your details.';

  @override
  String get errorLoginInvalid => 'Wrong email, phone or password.';

  @override
  String get errorEmailNotVerified => 'Your email is not verified yet.';

  @override
  String get errorAccountSuspended => 'Your account is suspended.';

  @override
  String get errorAccountExpired => 'Your account has expired.';

  @override
  String get errorEmailTaken => 'This email is already used.';

  @override
  String get errorPhoneTaken => 'This phone number is already used.';

  @override
  String errorOtpInvalid(int attempts) {
    return 'Wrong code. Tries left: $attempts';
  }

  @override
  String get errorOtpLocked => 'Too many tries. Get a new code.';

  @override
  String get errorOtpExpired => 'The code has expired. Get a new code.';

  @override
  String get errorPasswordChanged => 'Please register again.';

  @override
  String errorResendTooSoon(int seconds) {
    return 'Wait $seconds seconds and try again.';
  }

  @override
  String get bookNow => 'Book now';

  @override
  String get booking => 'Booking';

  @override
  String get bookingStatus => 'Booking status';

  @override
  String get bookingStepDates => 'Dates';

  @override
  String get bookingStepGuest => 'Guest info';

  @override
  String get bookingStepConfirm => 'Confirm';

  @override
  String get bookingStepFinish => 'Finish';

  @override
  String get checkIn => 'Check-in';

  @override
  String get checkOut => 'Check-out';

  @override
  String get startDate => 'Start date';

  @override
  String get endDate => 'End date';

  @override
  String get dates => 'Dates';

  @override
  String get months => 'Months';

  @override
  String get guests => 'Guests';

  @override
  String get adults => 'Adults';

  @override
  String get children => 'Children';

  @override
  String maxGuestsNote(int count) {
    return 'Up to $count guests';
  }

  @override
  String decrease(String label) {
    return 'Less: $label';
  }

  @override
  String increase(String label) {
    return 'More: $label';
  }

  @override
  String get next => 'Next';

  @override
  String get guestInfo => 'Guest information';

  @override
  String get guestInfoHint => 'Fill in the details for your booking.';

  @override
  String get guestEmail => 'Email (optional)';

  @override
  String get guestPhone => 'Phone (optional)';

  @override
  String get guestNameRequired => 'Enter your name.';

  @override
  String get guestEmailInvalid => 'Enter a valid email.';

  @override
  String get guestTextInvalid => 'There is a wrong character.';

  @override
  String guestTooLong(int max) {
    return 'At most $max characters.';
  }

  @override
  String get priceBreakdown => 'Price breakdown';

  @override
  String get taxesFees => 'Taxes & fees';

  @override
  String get discount => 'Discount';

  @override
  String get total => 'Total';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get payAtProperty => 'Pay at property';

  @override
  String get payAtPropertyHint => 'You pay when you arrive.';

  @override
  String get confirmBooking => 'Confirm booking';

  @override
  String get bookingConfirmed => 'Booking confirmed!';

  @override
  String get bookingConfirmedHint => 'Great choice! Your booking is all set.';

  @override
  String get bookingId => 'Booking ID';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get backToHome => 'Back to Home';

  @override
  String nightCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nights',
      one: '1 night',
    );
    return '$_temp0';
  }

  @override
  String dayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String monthCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String adultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adults',
      one: '1 adult',
    );
    return '$_temp0';
  }

  @override
  String childCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count children',
      one: '1 child',
    );
    return '$_temp0';
  }

  @override
  String get bookingNoAnswer =>
      'No answer from the server. You may already be booked, so check before you book again.';

  @override
  String get bookingInvalid => 'Check your dates and details.';

  @override
  String get bookingPaymentNotSupported =>
      'This payment method is not supported yet.';

  @override
  String get bookingHourNotSupported => 'Hourly listings can\'t be booked yet.';

  @override
  String get bookingTooManyGuests => 'Too many guests for this listing.';

  @override
  String get bookingForbidden => 'This account can\'t make bookings.';

  @override
  String get bookingOwnListing => 'You can\'t book your own listing.';

  @override
  String get bookingListingNotAvailable => 'This listing can\'t be booked now.';

  @override
  String get bookingOccupied => 'This listing is occupied now.';

  @override
  String get bookingDatesTaken => 'These dates are taken. Pick other dates.';

  @override
  String get bookingServiceDown =>
      'Could not check the listing. Please try again.';

  @override
  String get myBookings => 'My bookings';

  @override
  String get bookingsEmpty => 'No bookings yet.';

  @override
  String get viewDetail => 'View detail';

  @override
  String get listing => 'Listing';

  @override
  String get bookingPending => 'Pending';

  @override
  String get bookingStatusConfirmed => 'Confirmed';

  @override
  String get bookingCheckedIn => 'Checked in';

  @override
  String get bookingCompleted => 'Completed';

  @override
  String get bookingCancelled => 'Cancelled';

  @override
  String get bookingPast => 'Past';

  @override
  String get signInBookingTitle => 'Sign in to see your booking';

  @override
  String get signInBookingHint => 'Your bookings show here after you log in.';

  @override
  String get accountMenu => 'Menu';

  @override
  String get modeTenant => 'Tenant';

  @override
  String get modeOwner => 'Owner';

  @override
  String get becomeOwnerTitle => 'Become an owner?';

  @override
  String get becomeOwnerHint => 'Your free trial starts now.';

  @override
  String get becomeOwner => 'Become an owner';

  @override
  String get cancel => 'Cancel';

  @override
  String get alreadyOwner =>
      'You are already an owner or had a trial. Log in again.';

  @override
  String get myProperties => 'My Properties';

  @override
  String get ownerOnly => 'Log in as an owner to see this.';

  @override
  String get listingInReview => 'In review';

  @override
  String get listingLive => 'Live';

  @override
  String get listingChanges => 'Changes needed';

  @override
  String get listingRejected => 'Rejected';

  @override
  String get listingPaused => 'Paused';

  @override
  String get pausedCheckPlan => 'Paused. Check your plan.';

  @override
  String moderationReason(String date) {
    return 'Reason ($date)';
  }

  @override
  String get addListing => 'Add listing';

  @override
  String get addListingTitle => 'Add new listing';

  @override
  String get editListingTitle => 'Edit listing';

  @override
  String get edit => 'Edit';

  @override
  String get propertyType => 'Property type';

  @override
  String get listingDetails => 'Listing details';

  @override
  String get listingContact => 'Contact';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldDescription => 'Description';

  @override
  String get fieldPrice => 'Price (USD)';

  @override
  String get fieldPriceUnit => 'Price per';

  @override
  String get fieldDiscount => 'Discount';

  @override
  String get fieldSizeM2 => 'Size (m²)';

  @override
  String get fieldProvince => 'Province';

  @override
  String get fieldArea => 'Area';

  @override
  String get fieldAddress => 'Address';

  @override
  String get fieldMake => 'Make';

  @override
  String get fieldModel => 'Model';

  @override
  String get fieldYear => 'Year';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldPhone => 'Phone number';

  @override
  String get fieldTelegram => 'Telegram';

  @override
  String get notSet => 'Not set';

  @override
  String get submit => 'Submit';

  @override
  String get save => 'Save';

  @override
  String get resubmit => 'Send for review';

  @override
  String get saveFirst => 'Save your changes first.';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get photoLimitHint => 'Upload up to 10 photos';

  @override
  String get photoCover => 'Cover';

  @override
  String get photoSetCover => 'Use as cover';

  @override
  String get photoDelete => 'Delete photo';

  @override
  String get deletePhotoTitle => 'Delete this photo?';

  @override
  String get photoTooLarge => 'Photo is too large. 10 MB at most.';

  @override
  String get photoWrongType => 'Use a JPEG or PNG photo.';

  @override
  String get photoTooMany => 'At most 10 photos.';

  @override
  String get photoBroken => 'This photo can\'t be read.';

  @override
  String get photoPickFailed => 'Can\'t open your photos.';

  @override
  String get changeProfilePhoto => 'Change profile photo';

  @override
  String get changeCoverPhoto => 'Change cover photo';

  @override
  String get choosePhoto => 'Choose a photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photosNotUploaded =>
      'Listing sent, but some photos did not upload. Try them again now.';

  @override
  String get done => 'Done';

  @override
  String get listingSent => 'Sent. Waiting for review.';

  @override
  String get listingSaved => 'Saved.';

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discard => 'Discard';

  @override
  String get sendAgainTitle => 'Send again?';

  @override
  String get sendAgain => 'Send again';

  @override
  String get listingNoAnswer =>
      'No answer from the server. The listing may be saved, check My Properties before you send again.';

  @override
  String get listingInvalid =>
      'The server did not accept the details. Check them and try again.';

  @override
  String get listingNotFound => 'This listing was not found.';

  @override
  String get listingStatusInvalid => 'This listing can\'t be changed now.';

  @override
  String get checkFields => 'Check the marked fields.';

  @override
  String get fieldRequired => 'Fill in this field.';

  @override
  String get amountInvalid => 'Enter a number like 12 or 12.50.';

  @override
  String get percentTooHigh => 'At most 100%.';

  @override
  String get sizeTooSmall => 'Must be more than 0.';

  @override
  String get chooseOne => 'Choose one.';

  @override
  String numberRange(String min, String max) {
    return 'Enter a number from $min to $max.';
  }

  @override
  String get settings => 'Settings';

  @override
  String get viewAccount => 'View and manage your account';

  @override
  String get accountSection => 'Account';

  @override
  String get personalInfo => 'Personal information';

  @override
  String get preferenceSection => 'Preferences';

  @override
  String get currency => 'Currency';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get lightMode => 'Light mode';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get location => 'Location';

  @override
  String get profileSaved => 'Saved';

  @override
  String get errorLocationLength => '150 characters at most';

  @override
  String get errorBioLength => '500 characters at most';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountHint =>
      'This can\'t be undone. Your bookings stay, and owners still see your name, phone and email.';

  @override
  String get delete => 'Delete';

  @override
  String get accountDeleted => 'Your account is deleted.';

  @override
  String get errorWrongPassword => 'Wrong password.';

  @override
  String get errorOwnerDelete => 'Owners can\'t delete yet. Contact JulNow.';

  @override
  String get savedTitle => 'Favorite';

  @override
  String get signInWishlistTitle => 'Sign in to see your wishlist';

  @override
  String get signInWishlistHint =>
      'Save the places you love and find them here anytime.';

  @override
  String get wishlistEmpty => 'Nothing saved yet.';

  @override
  String get wishlistAdd => 'Save to Favorite';

  @override
  String get wishlistRemove => 'Remove from Favorite';

  @override
  String get upgradeToBusiness => 'Upgrade to Business';

  @override
  String get paymentMethods => 'Payment methods';

  @override
  String get plansTitle => 'Plans';

  @override
  String get signInPlansTitle => 'Sign in to see the plans';

  @override
  String get signInPlansHint => 'Publish your places and vehicles on JulNow.';

  @override
  String trialLength(int days) {
    return '$days days';
  }

  @override
  String planListings(int count) {
    return 'Up to $count active listings';
  }

  @override
  String planTrialFree(int days) {
    return '$days-day free trial';
  }

  @override
  String get planNoCardNeeded => 'No card needed to start';

  @override
  String get planTrialThenStarter =>
      'If you save a card, Starter is charged to the default card when the trial ends.';

  @override
  String get planTenantPaidHint =>
      'For Starter or Pro you first become an owner and the free trial starts. Then you pay. The trial days left are kept.';

  @override
  String get planDaysKept => 'The trial days that are left are kept.';

  @override
  String get planNoChange => 'You have a paid plan. It can\'t be changed now.';

  @override
  String get currentPlan => 'Current plan';

  @override
  String get recommended => 'Recommended';

  @override
  String get startTrial => 'Start free trial';

  @override
  String get choosePlan => 'Choose plan';

  @override
  String becomeOwnerPayHint(String plan) {
    return 'Your free trial starts now. Then you pay for $plan. The trial days left are kept.';
  }

  @override
  String get planTrialRunning => 'Free trial';

  @override
  String get planActive => 'Active';

  @override
  String get planEnded => 'Ended';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String listingsUsed(int used, int limit) {
    return 'Listings used: $used / $limit';
  }

  @override
  String planEndsOn(String date) {
    return 'Ends $date';
  }

  @override
  String planRenewsOn(String date) {
    return 'Renews $date';
  }

  @override
  String get planLate => 'Payment late';

  @override
  String planLateHint(String date) {
    return 'Your plan is not paid. Pay before $date, or your listings are paused.';
  }

  @override
  String get payNow => 'Pay now';

  @override
  String planCancelledHint(String date) {
    return 'Cancelled. The plan stays until $date and is not renewed.';
  }

  @override
  String get cancelPlan => 'Cancel plan';

  @override
  String get resumePlan => 'Keep renewing';

  @override
  String get cancelPlanTitle => 'Cancel this plan?';

  @override
  String cancelPlanHint(String date) {
    return 'You keep the plan until $date. Then your listings are paused. No card is charged.';
  }

  @override
  String get keepPlan => 'Keep plan';

  @override
  String get errorPlanTooLow =>
      'Your plan is late. Pay for the same plan or a higher one.';

  @override
  String get errorPlanNotRunning =>
      'This plan is not running, so it can\'t be changed.';

  @override
  String get seePlans => 'See plans';

  @override
  String get noRunningPlan =>
      'No running plan. Choose a plan to publish listings.';

  @override
  String get limitReached => 'You reached your listing limit.';

  @override
  String get errorPlanRequired =>
      'You need a running plan to publish. Choose a plan.';

  @override
  String get errorListingLimit => 'Your plan\'s listing limit is reached.';

  @override
  String get errorTryLater => 'We can\'t check your plan now. Try again later.';

  @override
  String get testMode => 'Test mode';

  @override
  String get testModeHint =>
      'Test cards only, no real money.\n4242 4242 4242 4242: works\n4000 0000 0000 0002: declined\n4000 0000 0000 9995: not enough money';

  @override
  String get noCards => 'No saved cards.';

  @override
  String get defaultCard => 'Default';

  @override
  String get setDefault => 'Set as default';

  @override
  String get cardOptions => 'Card options';

  @override
  String get deleteCardTitle => 'Delete this card?';

  @override
  String get cardDetail => 'Card details';

  @override
  String get cardNumber => 'Card number';

  @override
  String get cardExpiry => 'Expiry (MM/YY)';

  @override
  String get cardCvv => 'CVV';

  @override
  String get cardChargeHint =>
      'Adding a card does not charge it. The default card is charged when your trial or paid period ends.';

  @override
  String get addCard => 'Add card';

  @override
  String get cardSaved => 'Card saved';

  @override
  String get errorCardNumber => 'Enter the 16 digits of the card';

  @override
  String get errorCardExpiryFormat => 'Use MM/YY';

  @override
  String get errorCardCvv => 'Enter 3 digits';

  @override
  String get errorTestCardOnly => 'Only the test cards work here.';

  @override
  String get errorCardExpired => 'This card is expired.';

  @override
  String get errorCardExists => 'You already saved this card.';

  @override
  String get errorCardLimit => 'You can save 5 cards at most.';

  @override
  String get errorCardGone => 'This card is gone. Pick another one.';

  @override
  String get checkoutTitle => 'Confirm & Pay';

  @override
  String get checkoutPeriod => 'Period';

  @override
  String get addOrChangeCard => 'Add or manage cards';

  @override
  String get errorCardDeclined =>
      'The card was declined. Try again or use another card.';

  @override
  String get errorInsufficientFunds =>
      'Not enough money on the card. Try again or use another card.';

  @override
  String get errorInvoiceChanged =>
      'The invoice changed. Check it and try again.';

  @override
  String get errorAlreadySubscribed =>
      'You already have a paid plan. It can\'t be changed now.';

  @override
  String get paymentDone => 'Payment successful';

  @override
  String paymentDoneHint(String plan, String date) {
    return '$plan is active until $date.';
  }

  @override
  String get comingSoonTitle => 'Coming soon';

  @override
  String get comingSoonText =>
      'This feature is still in development. It will be available in the next version.';

  @override
  String get notifications => 'Notifications';

  @override
  String get filter => 'Filter';

  @override
  String get moreOptions => 'More options';

  @override
  String get share => 'Share';

  @override
  String get report => 'Report';

  @override
  String get block => 'Block';

  @override
  String get tabOverview => 'Overview';

  @override
  String get tabAmenities => 'Amenities';

  @override
  String get tabReviews => 'Reviews';

  @override
  String get message => 'Message';

  @override
  String get supportSection => 'Support';

  @override
  String get helpCenter => 'Help Center';

  @override
  String get termsPrivacy => 'Terms & Privacy';

  @override
  String get ownerDashboard => 'Dashboard';

  @override
  String get tenantRoster => 'Tenant Roster';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get agreeTerms => 'By registering you agree to our';

  @override
  String get termsOfService => 'Terms of service';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get needHelp => 'Need help?';

  @override
  String get cardPayment => 'Credit/Debit card';

  @override
  String get downloadReceipt => 'Download receipt';

  @override
  String get currentLocation => 'Current Location';

  @override
  String provinceCambodia(String province) {
    return '$province, Cambodia';
  }

  @override
  String get chooseProvince => 'Choose a province';

  @override
  String get featuredProperties => 'Featured properties';

  @override
  String get newestProperties => 'Newest properties';

  @override
  String get nearYou => 'Near You';

  @override
  String nearYouEmpty(String province) {
    return 'No listings in $province yet.';
  }

  @override
  String get myProfile => 'My Profile';
}
