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
  String get fullName => 'ឈ្មោះពេញ';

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
  String get bookingDatesTaken => 'ថ្ងៃនេះមានគេកក់ហើយ។ សូមរើសថ្ងៃផ្សេង។';

  @override
  String get bookingServiceDown =>
      'មិនអាចពិនិត្យការបង្ហោះបានទេ។ សូមព្យាយាមម្តងទៀត។';
}
