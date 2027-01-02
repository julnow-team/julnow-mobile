// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Khmer Central Khmer (`km`).
class AppLocalizationsKm extends AppLocalizations {
  AppLocalizationsKm([String locale = 'km']) : super(locale);

  @override
  String get appTitle => 'JulNow';

  @override
  String get categoriesTitle => 'ប្រភេទ';

  @override
  String get categoryAll => 'ទាំងអស់';

  @override
  String get categoriesEmpty => 'មិនទាន់មានប្រភេទនៅឡើយទេ។';

  @override
  String get listingsEmpty => 'មិនទាន់មានការបង្ហោះទេ។';

  @override
  String get searchHint => 'ស្វែងរក';

  @override
  String get searchClear => 'លុប';

  @override
  String get searchEmpty => 'រកមិនឃើញទេ។';

  @override
  String get logOut => 'ចាកចេញ';

  @override
  String get logIn => 'ចូលគណនី';

  @override
  String get email => 'អ៊ីមែល';

  @override
  String get password => 'ពាក្យសម្ងាត់';

  @override
  String get language => 'ភាសា';

  @override
  String get tryAgain => 'ព្យាយាមម្តងទៀត';

  @override
  String get emptyList => 'មិនទាន់មានទិន្នន័យនៅឡើយទេ។';

  @override
  String get errorNetwork =>
      'ភ្ជាប់មិនបានទេ។ សូមពិនិត្យអ៊ីនធឺណិត ហើយព្យាយាមម្តងទៀត។';

  @override
  String get errorUnauthorized => 'សូមចូលគណនីម្តងទៀត។';

  @override
  String get errorForbidden => 'អ្នកមិនមានសិទ្ធិធ្វើការនេះទេ។';

  @override
  String get errorNotFound => 'រកមិនឃើញទេ។';

  @override
  String get errorServer => 'មានបញ្ហាបន្តិច។ សូមព្យាយាមម្តងទៀតពេលក្រោយ។';

  @override
  String get errorUnknown => 'មានបញ្ហាបន្តិច។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get priceMonth => '/ខែ';

  @override
  String get priceNight => '/យប់';

  @override
  String get priceDay => '/ថ្ងៃ';

  @override
  String get priceHour => '/ម៉ោង';

  @override
  String discountAmount(String amount) {
    return 'បញ្ចុះ $amount';
  }

  @override
  String get detailGone => 'មិនមានការបង្ហោះនេះទៀតទេ។';

  @override
  String get detailAbout => 'អំពី';

  @override
  String get detailInfo => 'ព័ត៌មានសំខាន់';

  @override
  String get infoType => 'ប្រភេទ';

  @override
  String get infoBedrooms => 'បន្ទប់គេង';

  @override
  String get infoBathrooms => 'បន្ទប់ទឹក';

  @override
  String get infoSize => 'ទំហំ';

  @override
  String get infoFloor => 'ជាន់';

  @override
  String get infoFacing => 'ទិស';

  @override
  String get infoBedType => 'ប្រភេទគ្រែ';

  @override
  String get infoFurnished => 'គ្រឿងសង្ហារិម';

  @override
  String get infoBuildingAge => 'អាយុអគារ';

  @override
  String get infoPets => 'អនុញ្ញាតសត្វចិញ្ចឹម';

  @override
  String get infoGuests => 'ភ្ញៀវអតិបរមា';

  @override
  String get infoSpec => 'លក្ខណៈ';

  @override
  String get furnishedFull => 'មានគ្រប់';

  @override
  String get furnishedPartly => 'មានខ្លះ';

  @override
  String get furnishedNone => 'គ្មាន';

  @override
  String get answerYes => 'បាទ/ចាស';

  @override
  String get answerNo => 'ទេ';

  @override
  String get statusAvailable => 'ទំនេរ';

  @override
  String get statusOccupied => 'មិនទំនេរ';

  @override
  String bedCount(int count) {
    return '$count គ្រែ';
  }

  @override
  String bathCount(int count) {
    return '$count បន្ទប់ទឹក';
  }

  @override
  String yearCount(int count) {
    return '$count ឆ្នាំ';
  }

  @override
  String vehicleModel(String model) {
    return 'ម៉ូដែល៖ $model';
  }

  @override
  String get showPassword => 'បង្ហាញពាក្យសម្ងាត់';

  @override
  String get hidePassword => 'លាក់ពាក្យសម្ងាត់';

  @override
  String get navHome => 'ទំព័រដើម';

  @override
  String get navSaved => 'បានរក្សាទុក';

  @override
  String get navChat => 'ឆាត';

  @override
  String get navBookings => 'ការកក់';

  @override
  String get navProfile => 'គណនី';

  @override
  String get getStarted => 'ចាប់ផ្ដើម';

  @override
  String get haveAccount => 'មានគណនីហើយ';

  @override
  String get loginWelcome => 'សូមស្វាគមន៍!';

  @override
  String get loginSubtitle => 'ចូលគណនីរបស់អ្នក';

  @override
  String get emailOrPhone => 'Email ឬលេខទូរស័ព្ទ';

  @override
  String get noAccount => 'មិនទាន់មានគណនី?';

  @override
  String get register => 'ចុះឈ្មោះ';

  @override
  String get registerTitle => 'បង្កើតគណនី';

  @override
  String get registerSubtitle => 'ចូលរួមជាមួយ JulNow';

  @override
  String get fullName => 'ឈ្មោះពេញ';

  @override
  String get phoneOptional => 'លេខទូរស័ព្ទ (មិនបង្ខំ)';

  @override
  String get confirmPassword => 'បញ្ជាក់ពាក្យសម្ងាត់';

  @override
  String get otpTitle => 'បញ្ចូល OTP';

  @override
  String get otpSentTo => 'បានផ្ញើលេខកូដ 6 ខ្ទង់ទៅ';

  @override
  String get otpEnterCode => 'បញ្ចូលលេខកូដខាងក្រោម';

  @override
  String get otpCode => 'លេខកូដ 6 ខ្ទង់';

  @override
  String get otpConfirm => 'បញ្ជាក់ OTP';

  @override
  String get otpResend => 'ផ្ញើកូដម្តងទៀត';

  @override
  String otpResendIn(int seconds) {
    return 'ផ្ញើម្តងទៀតក្នុង ${seconds}s';
  }

  @override
  String get otpSent => 'បានផ្ញើកូដ។';

  @override
  String get otpValidNote => 'OTP មានសុពលភាព 5 នាទី';

  @override
  String get registerAgain => 'ចុះឈ្មោះម្តងទៀត';

  @override
  String get errorRequired => 'ត្រូវបំពេញ';

  @override
  String get errorNameLength => 'យ៉ាងច្រើន 100 តួ';

  @override
  String get errorEmail => 'Email មិនត្រឹមត្រូវ';

  @override
  String get errorPhone => 'លេខទូរស័ព្ទមិនត្រឹមត្រូវ';

  @override
  String get errorPasswordShort => 'យ៉ាងតិច 8 តួ';

  @override
  String get errorPasswordLong => 'ពាក្យសម្ងាត់វែងពេក';

  @override
  String get errorPasswordMatch => 'ពាក្យសម្ងាត់មិនដូចគ្នា';

  @override
  String get errorCode => 'បញ្ចូលឱ្យគ្រប់ 6 ខ្ទង់';

  @override
  String get errorValidation => 'សូមពិនិត្យព័ត៌មាន។';

  @override
  String get errorLoginInvalid => 'Email លេខទូរស័ព្ទ ឬពាក្យសម្ងាត់ខុស។';

  @override
  String get errorEmailNotVerified => 'Email មិនទាន់បានបញ្ជាក់។';

  @override
  String get errorAccountSuspended => 'គណនីត្រូវបានផ្អាក។';

  @override
  String get errorAccountExpired => 'គណនីផុតកំណត់ហើយ។';

  @override
  String get errorEmailTaken => 'Email នេះមានគេប្រើហើយ។';

  @override
  String get errorPhoneTaken => 'លេខនេះមានគេប្រើហើយ។';

  @override
  String errorOtpInvalid(int attempts) {
    return 'កូដខុស។ នៅសល់ $attempts ដង';
  }

  @override
  String get errorOtpLocked => 'ខុសច្រើនដងពេក។ សូមយកកូដថ្មី។';

  @override
  String get errorOtpExpired => 'កូដផុតកំណត់។ សូមយកកូដថ្មី។';

  @override
  String get errorPasswordChanged => 'សូមចុះឈ្មោះម្តងទៀត។';

  @override
  String errorResendTooSoon(int seconds) {
    return 'រង់ចាំ $seconds វិនាទី។';
  }

  @override
  String get bookNow => 'កក់ឥឡូវ';

  @override
  String get booking => 'ការកក់';

  @override
  String get bookingStatus => 'ស្ថានភាពការកក់';

  @override
  String get bookingStepDates => 'កាលបរិច្ឆេទ';

  @override
  String get bookingStepGuest => 'ព័ត៌មានភ្ញៀវ';

  @override
  String get bookingStepConfirm => 'បញ្ជាក់';

  @override
  String get bookingStepFinish => 'រួចរាល់';

  @override
  String get checkIn => 'ថ្ងៃចូល';

  @override
  String get checkOut => 'ថ្ងៃចេញ';

  @override
  String get startDate => 'ថ្ងៃចាប់ផ្ដើម';

  @override
  String get endDate => 'ថ្ងៃបញ្ចប់';

  @override
  String get dates => 'កាលបរិច្ឆេទ';

  @override
  String get months => 'ចំនួនខែ';

  @override
  String get guests => 'ភ្ញៀវ';

  @override
  String get adults => 'មនុស្សធំ';

  @override
  String get children => 'កុមារ';

  @override
  String maxGuestsNote(int count) {
    return 'ភ្ញៀវច្រើនបំផុត $count នាក់';
  }

  @override
  String decrease(String label) {
    return 'បន្ថយ $label';
  }

  @override
  String increase(String label) {
    return 'បន្ថែម $label';
  }

  @override
  String get next => 'បន្ទាប់';

  @override
  String get guestInfo => 'ព័ត៌មានភ្ញៀវ';

  @override
  String get guestInfoHint => 'សូមបំពេញព័ត៌មានសម្រាប់ការកក់។';

  @override
  String get guestEmail => 'Email (មិនចាំបាច់)';

  @override
  String get guestPhone => 'លេខទូរស័ព្ទ (មិនចាំបាច់)';

  @override
  String get guestNameRequired => 'សូមបញ្ចូលឈ្មោះ។';

  @override
  String get guestEmailInvalid => 'Email មិនត្រឹមត្រូវ។';

  @override
  String get guestTextInvalid => 'មានតួអក្សរមិនត្រឹមត្រូវ។';

  @override
  String guestTooLong(int max) {
    return 'ច្រើនបំផុត $max តួ។';
  }

  @override
  String get priceBreakdown => 'តម្លៃលម្អិត';

  @override
  String get taxesFees => 'ពន្ធ និងថ្លៃសេវា';

  @override
  String get discount => 'បញ្ចុះតម្លៃ';

  @override
  String get total => 'សរុប';

  @override
  String get paymentMethod => 'វិធីបង់ប្រាក់';

  @override
  String get payAtProperty => 'បង់ពេលទៅដល់';

  @override
  String get payAtPropertyHint => 'អ្នកបង់ប្រាក់ពេលទៅដល់។';

  @override
  String get confirmBooking => 'បញ្ជាក់ការកក់';

  @override
  String get bookingConfirmed => 'កក់បានជោគជ័យ!';

  @override
  String get bookingConfirmedHint => 'ការកក់របស់អ្នករួចរាល់ហើយ។';

  @override
  String get bookingId => 'លេខកក់';

  @override
  String get copy => 'ចម្លង';

  @override
  String get copied => 'បានចម្លង';

  @override
  String get backToHome => 'ទៅទំព័រដើម';

  @override
  String nightCount(int count) {
    return '$count យប់';
  }

  @override
  String dayCount(int count) {
    return '$count ថ្ងៃ';
  }

  @override
  String monthCount(int count) {
    return '$count ខែ';
  }

  @override
  String adultCount(int count) {
    return 'មនុស្សធំ $count';
  }

  @override
  String childCount(int count) {
    return 'កុមារ $count';
  }

  @override
  String get bookingNoAnswer =>
      'មិនបានទទួលចម្លើយទេ។ ការកក់អាចរួចហើយ សូមពិនិត្យសិន។';

  @override
  String get bookingInvalid => 'សូមពិនិត្យកាលបរិច្ឆេទ និងព័ត៌មាន។';

  @override
  String get bookingPaymentNotSupported => 'មិនទាន់ប្រើវិធីបង់ប្រាក់នេះបានទេ។';

  @override
  String get bookingHourNotSupported => 'មិនទាន់អាចកក់តាមម៉ោងបានទេ។';

  @override
  String get bookingTooManyGuests => 'ចំនួនភ្ញៀវលើសកំណត់។';

  @override
  String get bookingForbidden => 'គណនីនេះមិនអាចកក់បានទេ។';

  @override
  String get bookingOwnListing => 'មិនអាចកក់ការបង្ហោះរបស់ខ្លួនបានទេ។';

  @override
  String get bookingListingNotAvailable => 'ពេលនេះមិនអាចកក់បានទេ។';

  @override
  String get bookingOccupied => 'ពេលនេះមិនទំនេរទេ។';

  @override
  String get bookingDatesTaken => 'កាលបរិច្ឆេទនេះមានគេកក់ហើយ។ សូមរើសថ្ងៃផ្សេង។';

  @override
  String get bookingServiceDown =>
      'មិនអាចពិនិត្យការបង្ហោះបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get myBookings => 'ការកក់របស់ខ្ញុំ';

  @override
  String get bookingsEmpty => 'មិនទាន់មានការកក់ទេ។';

  @override
  String get viewDetail => 'មើលលម្អិត';

  @override
  String get listing => 'ការបង្ហោះ';

  @override
  String get bookingPending => 'កំពុងរង់ចាំ';

  @override
  String get bookingStatusConfirmed => 'បានបញ្ជាក់';

  @override
  String get bookingCheckedIn => 'បានចូល';

  @override
  String get bookingCompleted => 'បានបញ្ចប់';

  @override
  String get bookingCancelled => 'បានបោះបង់';

  @override
  String get bookingPast => 'ផុតកាលកំណត់';

  @override
  String get signInBookingTitle => 'ចូលគណនីដើម្បីមើលការកក់';

  @override
  String get signInBookingHint => 'ការកក់របស់អ្នកនឹងបង្ហាញនៅទីនេះ។';

  @override
  String get accountMenu => 'ម៉ឺនុយ';

  @override
  String get modeTenant => 'អ្នកជួល';

  @override
  String get modeOwner => 'ម្ចាស់';

  @override
  String get becomeOwnerTitle => 'ក្លាយជាម្ចាស់?';

  @override
  String get becomeOwnerHint => 'Free trial ចាប់ផ្ដើមឥឡូវ។';

  @override
  String get becomeOwner => 'ក្លាយជាម្ចាស់';

  @override
  String get cancel => 'បោះបង់';

  @override
  String get alreadyOwner => 'ធ្លាប់ប្រើ Trial ហើយ។ សូម login ម្ដងទៀត។';

  @override
  String get myProperties => 'ការបង្ហោះរបស់ខ្ញុំ';

  @override
  String get ownerOnly => 'សូម login ជាម្ចាស់។';

  @override
  String get listingInReview => 'កំពុងពិនិត្យ';

  @override
  String get listingLive => 'កំពុងបង្ហោះ';

  @override
  String get listingChanges => 'ត្រូវកែ';

  @override
  String get listingRejected => 'បានបដិសេធ';

  @override
  String get listingPaused => 'បានផ្អាក';

  @override
  String get pausedCheckPlan => 'បានផ្អាក។ សូមពិនិត្យ plan។';

  @override
  String moderationReason(String date) {
    return 'មូលហេតុ ($date)';
  }

  @override
  String get addListing => 'បន្ថែមការបង្ហោះ';

  @override
  String get addListingTitle => 'ការបង្ហោះថ្មី';

  @override
  String get editListingTitle => 'កែការបង្ហោះ';

  @override
  String get edit => 'កែ';

  @override
  String get propertyType => 'ប្រភេទ';

  @override
  String get listingDetails => 'ព័ត៌មានការបង្ហោះ';

  @override
  String get listingContact => 'ទំនាក់ទំនង';

  @override
  String get fieldTitle => 'ចំណងជើង';

  @override
  String get fieldDescription => 'ពិពណ៌នា';

  @override
  String get fieldPrice => 'តម្លៃ (USD)';

  @override
  String get fieldPriceUnit => 'គិតតម្លៃតាម';

  @override
  String get fieldDiscount => 'បញ្ចុះតម្លៃ';

  @override
  String get fieldSizeM2 => 'ទំហំ (m²)';

  @override
  String get fieldProvince => 'ខេត្ត/ក្រុង';

  @override
  String get fieldArea => 'តំបន់';

  @override
  String get fieldAddress => 'អាសយដ្ឋាន';

  @override
  String get fieldMake => 'ម៉ាក';

  @override
  String get fieldModel => 'ម៉ូដែល';

  @override
  String get fieldYear => 'ឆ្នាំផលិត';

  @override
  String get fieldName => 'ឈ្មោះ';

  @override
  String get fieldPhone => 'លេខទូរស័ព្ទ';

  @override
  String get fieldTelegram => 'Telegram';

  @override
  String get notSet => 'មិនបញ្ជាក់';

  @override
  String get submit => 'ដាក់ស្នើ';

  @override
  String get save => 'រក្សាទុក';

  @override
  String get resubmit => 'ផ្ញើពិនិត្យម្ដងទៀត';

  @override
  String get saveFirst => 'សូមរក្សាទុកជាមុន។';

  @override
  String get addPhoto => 'បន្ថែមរូបភាព';

  @override
  String get photoLimitHint => 'ដាក់បានដល់ 10 រូប';

  @override
  String get photoCover => 'រូបគម្រប';

  @override
  String get photoSetCover => 'ធ្វើជារូបគម្រប';

  @override
  String get photoDelete => 'លុបរូប';

  @override
  String get deletePhotoTitle => 'លុបរូបនេះ?';

  @override
  String get photoTooLarge => 'រូបធំពេក។ មិនលើស 10 MB។';

  @override
  String get photoWrongType => 'ប្រើបានតែរូប JPEG ឬ PNG។';

  @override
  String get photoTooMany => 'ដាក់បានតែ 10 រូប។';

  @override
  String get photoBroken => 'មិនអាចអានរូបនេះបានទេ។';

  @override
  String get photoPickFailed => 'មិនអាចបើករូបភាពបានទេ។';

  @override
  String get changeProfilePhoto => 'ប្ដូររូប Profile';

  @override
  String get changeCoverPhoto => 'ប្ដូររូបគម្រប';

  @override
  String get choosePhoto => 'ជ្រើសរូប';

  @override
  String get removePhoto => 'ដករូបចេញ';

  @override
  String get photosNotUploaded =>
      'បានផ្ញើ តែរូបខ្លះមិនទាន់ upload។ សូមសាកម្ដងទៀត។';

  @override
  String get done => 'រួចរាល់';

  @override
  String get listingSent => 'បានផ្ញើ។ កំពុងរង់ចាំពិនិត្យ។';

  @override
  String get listingSaved => 'បានរក្សាទុក។';

  @override
  String get discardTitle => 'បោះបង់ការកែប្រែ?';

  @override
  String get discard => 'បោះបង់';

  @override
  String get sendAgainTitle => 'ផ្ញើម្ដងទៀត?';

  @override
  String get sendAgain => 'ផ្ញើម្ដងទៀត';

  @override
  String get listingNoAnswer =>
      'Server មិនឆ្លើយតប។ ប្រហែលបានរក្សាទុកហើយ សូមពិនិត្យ «ការបង្ហោះរបស់ខ្ញុំ» មុនផ្ញើម្ដងទៀត។';

  @override
  String get listingInvalid =>
      'Server មិនទទួលព័ត៌មាននេះទេ។ សូមពិនិត្យ ហើយសាកម្ដងទៀត។';

  @override
  String get listingNotFound => 'រកមិនឃើញការបង្ហោះនេះទេ។';

  @override
  String get listingStatusInvalid => 'មិនអាចកែការបង្ហោះនេះនៅពេលនេះទេ។';

  @override
  String get checkFields => 'សូមពិនិត្យចន្លោះដែលមានកំហុស។';

  @override
  String get fieldRequired => 'សូមបំពេញចន្លោះនេះ។';

  @override
  String get amountInvalid => 'សូមបញ្ចូលលេខ ដូចជា 12 ឬ 12.50។';

  @override
  String get percentTooHigh => 'មិនលើស 100%។';

  @override
  String get sizeTooSmall => 'ត្រូវតែធំជាង 0។';

  @override
  String get chooseOne => 'សូមជ្រើសរើស។';

  @override
  String numberRange(String min, String max) {
    return 'សូមបញ្ចូលលេខពី $min ដល់ $max។';
  }

  @override
  String get settings => 'ការកំណត់';

  @override
  String get viewAccount => 'មើល និងកែ Account';

  @override
  String get accountSection => 'Account';

  @override
  String get personalInfo => 'ព័ត៌មានផ្ទាល់ខ្លួន';

  @override
  String get preferenceSection => 'ជម្រើស';

  @override
  String get currency => 'រូបិយប័ណ្ណ';

  @override
  String get darkMode => 'ផ្ទៃងងឹត';

  @override
  String get lightMode => 'ផ្ទៃភ្លឺ';

  @override
  String get editProfile => 'កែ Profile';

  @override
  String get location => 'ទីតាំង';

  @override
  String get profileSaved => 'បានរក្សាទុក';

  @override
  String get errorLocationLength => 'យ៉ាងច្រើន 150 តួ';

  @override
  String get errorBioLength => 'យ៉ាងច្រើន 500 តួ';

  @override
  String get deleteAccount => 'លុប Account';

  @override
  String get deleteAccountTitle => 'លុប Account?';

  @override
  String get deleteAccountHint =>
      'មិនអាចយកមកវិញបានទេ។ Booking នៅដដែល ហើយម្ចាស់នៅតែឃើញឈ្មោះ ទូរស័ព្ទ និង Email របស់អ្នក។';

  @override
  String get delete => 'លុប';

  @override
  String get accountDeleted => 'បានលុប Account ហើយ។';

  @override
  String get errorWrongPassword => 'Password មិនត្រឹមត្រូវ។';

  @override
  String get errorOwnerDelete => 'ម្ចាស់មិនទាន់លុបបានទេ។ សូមទាក់ទង JulNow។';

  @override
  String get savedTitle => 'ចូលចិត្ត';

  @override
  String get signInWishlistTitle => 'ចូលគណនីដើម្បីមើល Wishlist';

  @override
  String get signInWishlistHint =>
      'រក្សាទុកកន្លែងដែលអ្នកចូលចិត្ត ហើយមើលនៅទីនេះ។';

  @override
  String get wishlistEmpty => 'មិនទាន់មានអ្វីរក្សាទុកទេ។';

  @override
  String get wishlistAdd => 'រក្សាទុក';

  @override
  String get wishlistRemove => 'ដកចេញ';

  @override
  String get upgradeToBusiness => 'Upgrade to Business';

  @override
  String get paymentMethods => 'វិធីបង់ប្រាក់';

  @override
  String get plansTitle => 'Plan';

  @override
  String get signInPlansTitle => 'Login ដើម្បីមើល Plan';

  @override
  String get signInPlansHint => 'ដាក់ផ្ទះ ឬយានយន្តរបស់អ្នកលើ JulNow។';

  @override
  String trialLength(int days) {
    return '$days ថ្ងៃ';
  }

  @override
  String planListings(int count) {
    return 'បង្ហោះ Active បាន $count';
  }

  @override
  String planTrialFree(int days) {
    return 'Free trial $days ថ្ងៃ';
  }

  @override
  String get planNoCardNeeded => 'ចាប់ផ្ដើមបានដោយមិនចាំបាច់មាន card';

  @override
  String get planTrialThenStarter =>
      'បើមាន card ទុក ពេល Trial ចប់ នឹងកាត់ប្រាក់ Starter ពី card default។';

  @override
  String get planTenantPaidHint =>
      'សម្រាប់ Starter ឬ Pro អ្នកត្រូវក្លាយជាម្ចាស់ ហើយ Trial ចាប់ផ្ដើមមុន រួចបង់ប្រាក់។ ថ្ងៃ Trial ដែលនៅសល់មិនបាត់ទេ។';

  @override
  String get planDaysKept => 'ថ្ងៃ Trial ដែលនៅសល់មិនបាត់ទេ។';

  @override
  String get planNoChange => 'អ្នកមាន Plan បង់ប្រាក់ហើយ។ ឥឡូវប្ដូរមិនបានទេ។';

  @override
  String get currentPlan => 'Plan បច្ចុប្បន្ន';

  @override
  String get recommended => 'ណែនាំ';

  @override
  String get startTrial => 'ចាប់ផ្ដើម Free trial';

  @override
  String get choosePlan => 'ជ្រើស Plan';

  @override
  String becomeOwnerPayHint(String plan) {
    return 'Free trial ចាប់ផ្ដើមឥឡូវ។ បន្ទាប់មកបង់ប្រាក់ $plan។ ថ្ងៃ Trial ដែលនៅសល់មិនបាត់ទេ។';
  }

  @override
  String get planTrialRunning => 'Free trial';

  @override
  String get planActive => 'Active';

  @override
  String get planEnded => 'ផុតកំណត់';

  @override
  String daysLeft(int count) {
    return 'នៅសល់ $count ថ្ងៃ';
  }

  @override
  String listingsUsed(int used, int limit) {
    return 'បានបង្ហោះ $used / $limit';
  }

  @override
  String planEndsOn(String date) {
    return 'ចប់ថ្ងៃ $date';
  }

  @override
  String planRenewsOn(String date) {
    return 'បន្តថ្ងៃ $date';
  }

  @override
  String get planLate => 'យឺតបង់ប្រាក់';

  @override
  String planLateHint(String date) {
    return 'Plan មិនទាន់បានបង់ប្រាក់ទេ។ សូមបង់មុន $date បើមិនដូច្នេះ ការបង្ហោះនឹងត្រូវផ្អាក។';
  }

  @override
  String get payNow => 'បង់ឥឡូវ';

  @override
  String planCancelledHint(String date) {
    return 'បានបោះបង់។ Plan ប្រើបានដល់ថ្ងៃ $date ហើយមិនបន្តទេ។';
  }

  @override
  String get cancelPlan => 'បោះបង់ Plan';

  @override
  String get resumePlan => 'បន្ត Plan';

  @override
  String get cancelPlanTitle => 'បោះបង់ Plan នេះ?';

  @override
  String cancelPlanHint(String date) {
    return 'អ្នកប្រើ Plan បានដល់ថ្ងៃ $date។ បន្ទាប់មកការបង្ហោះនឹងត្រូវផ្អាក។ card មិនត្រូវកាត់ប្រាក់ទេ។';
  }

  @override
  String get keepPlan => 'ទុក Plan';

  @override
  String get errorPlanTooLow =>
      'Plan របស់អ្នកយឺតបង់ប្រាក់។ សូមបង់ Plan ដដែល ឬខ្ពស់ជាង។';

  @override
  String get errorPlanNotRunning => 'Plan នេះមិនដំណើរការទេ ដូច្នេះកែមិនបានទេ។';

  @override
  String get seePlans => 'មើល Plan';

  @override
  String get noRunningPlan => 'គ្មាន Plan ទេ។ សូមជ្រើស Plan ដើម្បីបង្ហោះ។';

  @override
  String get limitReached => 'បង្ហោះដល់ចំនួនកំណត់ហើយ។';

  @override
  String get errorPlanRequired => 'ត្រូវមាន Plan ដើម្បីបង្ហោះ។ សូមជ្រើស Plan។';

  @override
  String get errorListingLimit => 'ដល់ចំនួនកំណត់នៃ Plan ហើយ។';

  @override
  String get errorTryLater => 'ពិនិត្យ Plan មិនបានទេ។ សូមសាកម្ដងទៀតពេលក្រោយ។';

  @override
  String get testMode => 'Test mode';

  @override
  String get testModeHint =>
      'ប្រើតែ test card គ្មានលុយពិតទេ។\n4242 4242 4242 4242: ជោគជ័យ\n4000 0000 0000 0002: declined\n4000 0000 0000 9995: លុយមិនគ្រប់';

  @override
  String get noCards => 'មិនទាន់មាន card ទេ។';

  @override
  String get defaultCard => 'Default';

  @override
  String get setDefault => 'ប្រើជា default';

  @override
  String get cardOptions => 'ជម្រើស card';

  @override
  String get deleteCardTitle => 'លុប card នេះ?';

  @override
  String get cardDetail => 'ព័ត៌មាន card';

  @override
  String get cardNumber => 'លេខ card';

  @override
  String get cardExpiry => 'ផុតកំណត់ (MM/YY)';

  @override
  String get cardCvv => 'CVV';

  @override
  String get cardChargeHint =>
      'ការបន្ថែម card មិនកាត់ប្រាក់ទេ។ ពេល Trial ឬ Plan ចប់ card default នឹងត្រូវកាត់ប្រាក់។';

  @override
  String get addCard => 'បន្ថែម card';

  @override
  String get cardSaved => 'បានរក្សាទុក card';

  @override
  String get errorCardNumber => 'សូមបញ្ចូលលេខ card ១៦ ខ្ទង់';

  @override
  String get errorCardExpiryFormat => 'ប្រើ MM/YY';

  @override
  String get errorCardCvv => 'បញ្ចូល ៣ ខ្ទង់';

  @override
  String get errorTestCardOnly => 'ប្រើបានតែ test card ប៉ុណ្ណោះ។';

  @override
  String get errorCardExpired => 'card នេះផុតកំណត់ហើយ។';

  @override
  String get errorCardExists => 'អ្នកបានរក្សាទុក card នេះហើយ។';

  @override
  String get errorCardLimit => 'រក្សាទុកបានច្រើនបំផុត ៥ card។';

  @override
  String get errorCardGone => 'card នេះលែងមានហើយ។ សូមជ្រើស card ផ្សេង។';

  @override
  String get checkoutTitle => 'បញ្ជាក់ និងបង់ប្រាក់';

  @override
  String get checkoutPeriod => 'រយៈពេល';

  @override
  String get addOrChangeCard => 'បន្ថែម ឬកែ card';

  @override
  String get errorCardDeclined =>
      'card ត្រូវបានបដិសេធ។ សាកម្ដងទៀត ឬប្រើ card ផ្សេង។';

  @override
  String get errorInsufficientFunds =>
      'លុយក្នុង card មិនគ្រប់។ សាកម្ដងទៀត ឬប្រើ card ផ្សេង។';

  @override
  String get errorInvoiceChanged =>
      'Invoice បានប្ដូរ។ សូមពិនិត្យ ហើយសាកម្ដងទៀត។';

  @override
  String get errorAlreadySubscribed =>
      'អ្នកមាន Plan បង់ប្រាក់ហើយ។ ឥឡូវប្ដូរមិនបានទេ។';

  @override
  String get paymentDone => 'បង់ប្រាក់ជោគជ័យ';

  @override
  String paymentDoneHint(String plan, String date) {
    return '$plan ប្រើបានដល់ថ្ងៃ $date។';
  }

  @override
  String get comingSoonTitle => 'ឆាប់ៗនេះ';

  @override
  String get comingSoonText =>
      'មុខងារនេះកំពុងអភិវឌ្ឍ ហើយនឹងមានក្នុងកំណែបន្ទាប់។';

  @override
  String get notifications => 'ការជូនដំណឹង';

  @override
  String get filter => 'Filter';

  @override
  String get moreOptions => 'ជម្រើសផ្សេងទៀត';

  @override
  String get share => 'ចែករំលែក';

  @override
  String get report => 'រាយការណ៍';

  @override
  String get block => 'Block';

  @override
  String get tabOverview => 'ទូទៅ';

  @override
  String get tabAmenities => 'បរិក្ខារ';

  @override
  String get tabReviews => 'មតិ';

  @override
  String get message => 'ផ្ញើសារ';

  @override
  String get supportSection => 'ជំនួយ';

  @override
  String get helpCenter => 'មជ្ឈមណ្ឌលជំនួយ';

  @override
  String get termsPrivacy => 'លក្ខខណ្ឌ និងឯកជនភាព';

  @override
  String get ownerDashboard => 'Dashboard';

  @override
  String get tenantRoster => 'បញ្ជីអ្នកជួល';

  @override
  String get forgotPassword => 'ភ្លេចពាក្យសម្ងាត់?';

  @override
  String get agreeTerms => 'ការចុះឈ្មោះ មានន័យថាអ្នកយល់ព្រមនឹង';

  @override
  String get termsOfService => 'លក្ខខណ្ឌប្រើប្រាស់';

  @override
  String get privacyPolicy => 'គោលការណ៍ឯកជនភាព';

  @override
  String get needHelp => 'ត្រូវការជំនួយ?';

  @override
  String get cardPayment => 'Credit/Debit Card';

  @override
  String get downloadReceipt => 'ទាញយក Receipt';

  @override
  String get currentLocation => 'ទីតាំងបច្ចុប្បន្ន';

  @override
  String provinceCambodia(String province) {
    return '$province, កម្ពុជា';
  }

  @override
  String get chooseProvince => 'ជ្រើសរើសខេត្ត';

  @override
  String get featuredProperties => 'អចលនទ្រព្យពិសេស';

  @override
  String get newestProperties => 'អចលនទ្រព្យថ្មីៗ';

  @override
  String get nearYou => 'នៅជិតអ្នក';

  @override
  String nearYouEmpty(String province) {
    return 'មិនទាន់មានការបង្ហោះនៅ $province ទេ។';
  }

  @override
  String get myProfile => 'Profile របស់ខ្ញុំ';
}
