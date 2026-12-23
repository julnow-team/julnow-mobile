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
}
