import 'dart:convert';

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/error_text.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../auth/presentation/session_provider.dart';
import '../../booking/data/booking_dates.dart';
import '../../booking/presentation/booking_widgets.dart';
import '../../category/data/category.dart';
import '../../category/presentation/categories_provider.dart';
import '../../category/presentation/category_card.dart';
import '../../listing/data/listing_detail.dart';
import '../../listing/presentation/listings_provider.dart';
import '../../listing/presentation/price_text.dart';
import '../../listing/presentation/subcategory_chips.dart';
import '../../plan/presentation/plan_providers.dart';
import '../data/listing_request.dart';
import '../data/owner_listing.dart';
import '../data/owner_listing_repository.dart';
import 'listing_form_validators.dart';
import 'listing_photo_controller.dart';
import 'listing_photo_field.dart';
import 'my_listings_provider.dart';
import 'my_property_card.dart';

// Add a listing, or edit an own one when there is an id.
// Photos have their own endpoints: a new listing sends them after it is made.
class ListingFormScreen extends ConsumerWidget {
  const ListingFormScreen({super.key, this.id});

  final int? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    if (id == null) return const _ListingForm();

    final t = AppLocalizations.of(context);
    final listing = ref.watch(ownListingProvider(id));

    Widget page(Widget body) => Scaffold(
      appBar: AppBar(title: Text(t.editListingTitle)),
      body: body,
    );

    return listing.when(
      skipLoadingOnRefresh: !listing.hasError,
      loading: () => page(const LoadingView()),
      error: (error, stack) => page(
        error is ApiException && error.statusCode == 404
            ? EmptyView(message: t.listingNotFound)
            : ErrorView(
                error: error,
                onRetry: () => ref.invalidate(ownListingProvider(id)),
              ),
      ),
      data: (data) => data.canEdit
          ? _ListingForm(listing: data)
          : page(EmptyView(message: t.listingStatusInvalid)),
    );
  }
}

class _ListingForm extends ConsumerStatefulWidget {
  const _ListingForm({this.listing});

  final OwnerListing? listing; // null = a new one

  @override
  ConsumerState<_ListingForm> createState() => _ListingFormState();
}

class _ListingFormState extends ConsumerState<_ListingForm> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _discount = TextEditingController();
  final _maxGuests = TextEditingController();
  final _province = TextEditingController();
  final _area = TextEditingController();
  final _address = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _telegram = TextEditingController();
  final _email = TextEditingController();
  final _bedrooms = TextEditingController();
  final _bathrooms = TextEditingController();
  final _size = TextEditingController();
  final _floor = TextEditingController();
  final _facing = TextEditingController();
  final _age = TextEditingController();
  final _bedType = TextEditingController();
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _spec = TextEditingController();

  late final _controllers = [
    _title,
    _description,
    _price,
    _discount,
    _maxGuests,
    _province,
    _area,
    _address,
    _name,
    _phone,
    _telegram,
    _email,
    _bedrooms,
    _bathrooms,
    _size,
    _floor,
    _facing,
    _age,
    _bedType,
    _make,
    _model,
    _year,
    _spec,
  ];

  late final ListingPhotoController _photos;
  bool _sent = false; // the new listing is made, some photos are not up yet

  // To jump to a wrong field: its controller, 'type' or 'unit'
  final _focusNodes = <Object, FocusNode>{};

  // What the user picked, null = the first one or the default
  String? _category;
  String? _subcategory;
  String? _unit;
  String _discountType = 'PERCENT';
  String? _furnished;
  bool? _petFriendly;

  // From the server, they change after a save
  String? _status;
  OwnerListing? _current;

  late String _saved; // the form as it was loaded or saved
  bool _showErrors = false;
  bool _sending = false;
  bool _noAnswer = false; // a new listing may already be saved
  Object? _error;

  bool get _isNew => widget.listing == null;
  bool get _dirty => _snapshot() != _saved;

  @override
  void initState() {
    super.initState();
    final listing = widget.listing;
    if (listing != null) _fill(listing);
    _saved = _snapshot();
    _photos = ListingPhotoController(
      ref.read(ownerListingRepositoryProvider),
      listingId: listing?.detail.id,
      saved: listing?.photos ?? const [],
      onServerChange: _reload,
    )..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _photos.dispose();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _fill(OwnerListing listing) {
    String number(num? value) {
      if (value == null) return '';
      return value == value.roundToDouble() ? '${value.round()}' : '$value';
    }

    final detail = listing.detail;
    final property = detail.property;
    final vehicle = detail.vehicle;
    _current = listing;
    _status = listing.status;
    _category = detail.category;
    _subcategory = detail.subcategory;
    _unit = detail.priceUnit;
    _title.text = detail.title;
    _description.text = detail.description ?? '';
    _price.text = number(detail.price);
    if (detail.discountType != 'NONE') {
      _discountType = detail.discountType;
      _discount.text = number(detail.discountValue);
    }
    _maxGuests.text = number(detail.maxGuests);
    _province.text = detail.province;
    _area.text = detail.area ?? '';
    _address.text = detail.address ?? '';
    _name.text = listing.contact.name ?? '';
    _phone.text = listing.contact.phone ?? '';
    _telegram.text = listing.contact.telegram ?? '';
    _email.text = listing.contact.email ?? '';
    _bedrooms.text = number(property?.bedrooms);
    _bathrooms.text = number(property?.bathrooms);
    _size.text = number(property?.sizeM2);
    _floor.text = property?.floor ?? '';
    _facing.text = property?.facing ?? '';
    _furnished = property?.furnished;
    _age.text = number(property?.buildingAgeYears);
    _petFriendly = property?.petFriendly;
    _bedType.text = property?.bedType ?? '';
    _make.text = vehicle?.make ?? '';
    _model.text = vehicle?.model ?? '';
    _year.text = number(vehicle?.year);
    _spec.text = vehicle?.spec ?? '';
  }

  String _snapshot() {
    return jsonEncode([
      for (final controller in _controllers) controller.text,
      _category,
      _subcategory,
      _unit,
      // The % and $ switch alone changes nothing
      _discount.text.trim().isEmpty ? null : _discountType,
      _furnished,
      _petFriendly,
    ]);
  }

  ListingCategory? _selectedCategory(List<ListingCategory> categories) {
    final code = _category;
    if (code == null) return categories.firstOrNull;
    return categories.where((c) => c.code == code).firstOrNull;
  }

  Subcategory? _selectedSubcategory(ListingCategory? category) {
    final all = category?.subcategories ?? const <Subcategory>[];
    final code = _subcategory;
    if (code == null) return all.firstOrNull;
    return all.where((s) => s.code == code).firstOrNull;
  }

  // HOUR can't be booked yet, so it is never the starting value
  String? _priceUnit(Subcategory? subcategory) {
    final picked = _unit;
    if (picked != null) return picked;
    final standard = subcategory?.defaultPriceUnit;
    return standard == 'HOUR' ? null : standard;
  }

  FocusNode _focusNode(Object field) =>
      _focusNodes.putIfAbsent(field, FocusNode.new);

  // The message of every wrong field that is on screen, from top to bottom
  Map<TextEditingController, String?> _errors(AppLocalizations t, bool travel) {
    return {
      _title: textError(t, _title.text, 150, required: true),
      if (travel) ...{
        _make: textError(t, _make.text, 50),
        _model: textError(t, _model.text, 50),
        _year: wholeError(t, _year.text, 1900, 2100),
        _spec: textError(t, _spec.text, 255),
      } else ...{
        _bedrooms: wholeError(t, _bedrooms.text, 0, 32767),
        _bathrooms: wholeError(t, _bathrooms.text, 0, 32767),
        _facing: textError(t, _facing.text, 20),
        _size: sizeError(t, _size.text),
        _floor: textError(t, _floor.text, 20),
        _bedType: textError(t, _bedType.text, 50),
        _age: wholeError(t, _age.text, 0, 32767),
      },
      _price: priceError(t, _price.text),
      _discount: discountError(t, _discount.text, _discountType),
      _maxGuests: wholeError(t, _maxGuests.text, 1, 32767),
      _description: textError(t, _description.text, 5000, required: true),
      _province: textError(t, _province.text, 50, required: true),
      _area: textError(t, _area.text, 100),
      _address: textError(t, _address.text, 255),
      _name: textError(t, _name.text, 100),
      _phone: textError(t, _phone.text, 60),
      _telegram: textError(t, _telegram.text, 150),
      _email: emailError(t, _email.text),
    };
  }

  // The first wrong thing on screen, null when all is fine
  Object? _firstWrong(
    Map<TextEditingController, String?> errors,
    String? subcategory,
    String? unit,
  ) {
    if (subcategory == null) return 'type';
    for (final entry in errors.entries) {
      // The unit sits between the price and the discount
      if (entry.key == _discount && unit == null) return 'unit';
      if (entry.value != null) return entry.key;
    }
    return null;
  }

  // Submit is far below, so go to the field once its message is drawn
  void _showField(Object field) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final node = _focusNode(field);
      final target = node.context;
      if (target == null) return;
      Scrollable.ensureVisible(target, alignment: 0.2);
      node.requestFocus();
    });
  }

  ListingRequest _request(String category, String subcategory, String unit) {
    String? text(TextEditingController field) {
      final value = field.text.trim();
      return value.isEmpty ? null : value;
    }

    int? whole(TextEditingController field) => int.tryParse(field.text.trim());
    double? decimal(TextEditingController field) =>
        double.tryParse(field.text.trim());

    final current = _current;
    final discount = decimal(_discount);
    final travel = category == 'TRAVEL';

    return ListingRequest(
      subcategory: subcategory,
      title: _title.text.trim(),
      description: _description.text.trim(),
      price: decimal(_price)!,
      priceUnit: unit,
      discountType: discount == null ? 'NONE' : _discountType,
      discountValue: discount ?? 0,
      // Not on the form, kept as they are
      feeType: current?.detail.feeType ?? 'NONE',
      feeValue: current?.detail.feeValue ?? 0,
      latitude: current?.latitude,
      longitude: current?.longitude,
      availability: current?.detail.availability,
      maxGuests: whole(_maxGuests),
      province: _province.text.trim(),
      area: text(_area),
      address: text(_address),
      contact: ListingContact(
        name: text(_name),
        phone: text(_phone),
        email: text(_email),
        telegram: text(_telegram),
      ),
      property: travel
          ? null
          : PropertyDetails(
              bedrooms: whole(_bedrooms),
              bathrooms: whole(_bathrooms),
              sizeM2: decimal(_size),
              floor: text(_floor),
              facing: text(_facing),
              furnished: _furnished,
              buildingAgeYears: whole(_age),
              petFriendly: _petFriendly,
              bedType: text(_bedType),
            ),
      vehicle: travel
          ? VehicleDetails(
              make: text(_make),
              model: text(_model),
              year: whole(_year),
              spec: text(_spec),
            )
          : null,
    );
  }

  Future<bool> _confirm(String title, String action) async {
    final t = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return yes == true;
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/my-properties');
    }
  }

  void _message(String text) {
    // The newest one shows at once
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  // The list and the public pages load again
  void _reload() {
    ref.invalidate(myListingsProvider);
    final id = widget.listing?.detail.id;
    if (id != null) ref.invalidate(listingDetailProvider(id));
    ref.invalidate(listingFeedProvider);
    ref.invalidate(homeSectionsProvider);
  }

  // Runs one call at a time and keeps the form when it fails
  Future<void> _send(Future<void> Function() call) async {
    if (_sending) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await call();
    } catch (error) {
      if (!mounted) return;
      final code = error is ApiException ? error.code : null;
      if (code == OwnerListingRepository.noAnswer) _noAnswer = true;
      // The list on the screen before this one is out of date
      if (code == OwnerListingRepository.noAnswer ||
          code == 'STATUS_INVALID' ||
          code == 'LISTING_NOT_FOUND') {
        _reload();
      }
      // The plan card and the plans screen load again
      if (code == 'PLAN_REQUIRED' || code == 'LISTING_LIMIT') {
        ref.invalidate(subscriptionProvider);
        ref.invalidate(activeCountProvider);
      }
      setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _save(ListingCategory? category, Subcategory? picked) async {
    if (_sending) return;
    final t = AppLocalizations.of(context);
    // An old subcategory may be missing from the list, the listing keeps it
    final categoryCode = category?.code ?? _category;
    final subcategory = picked?.code ?? _subcategory;
    final unit = _priceUnit(picked);
    setState(() {
      _showErrors = true;
      _error = null;
    });
    if (categoryCode == null) return;
    final errors = _errors(t, categoryCode == 'TRAVEL');
    final wrong = _firstWrong(errors, subcategory, unit);
    if (wrong != null) return _showField(wrong);
    if (subcategory == null || unit == null) return;
    if (_noAnswer && !await _confirm(t.sendAgainTitle, t.sendAgain)) return;
    if (!mounted) return;

    final request = _request(categoryCode, subcategory, unit);
    final sent = _snapshot();
    final repository = ref.read(ownerListingRepositoryProvider);

    await _send(() async {
      if (_isNew) {
        final created = await repository.create(request);
        if (!mounted) return;
        _reload();
        await _photos.uploadTo(created.detail.id);
        if (!mounted) return;
        // Stay, so the photos that failed can be sent again
        if (_photos.waiting.isNotEmpty) {
          setState(() {
            _sent = true;
            _saved = sent;
          });
          return;
        }
        _message(t.listingSent);
        _leave();
        return;
      }
      final saved = await repository.update(widget.listing!.detail.id, request);
      if (!mounted) return;
      _reload();
      _message(t.listingSaved);
      // A changed listing stays here, to send it back to review
      // Photos that failed keep the form open too
      if (saved.status != 'CHANGES_REQUESTED' && _photos.waiting.isEmpty) {
        return _leave();
      }
      setState(() {
        _current = saved;
        _status = saved.status;
        _saved = sent;
      });
    });
  }

  Future<void> _resubmit() async {
    final t = AppLocalizations.of(context);
    final repository = ref.read(ownerListingRepositoryProvider);
    await _send(() async {
      await repository.resubmit(widget.listing!.detail.id);
      if (!mounted) return;
      _reload();
      _message(t.listingSent);
      _leave();
    });
  }

  String _errorMessage(Object error) {
    final t = AppLocalizations.of(context);
    final code = error is ApiException ? error.code : null;
    return switch (code) {
      OwnerListingRepository.noAnswer => t.listingNoAnswer,
      'VALIDATION_FAILED' => t.listingInvalid,
      'LISTING_NOT_FOUND' => t.listingNotFound,
      'STATUS_INVALID' => t.listingStatusInvalid,
      'PLAN_REQUIRED' => t.errorPlanRequired,
      'LISTING_LIMIT' => t.errorListingLimit,
      _ => errorText(context, error),
    };
  }

  Widget _field(
    String label,
    TextEditingController controller,
    Map<TextEditingController, String?> errors, {
    TextInputType? keyboard,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppTextField(
        label: label,
        controller: controller,
        focusNode: _focusNode(controller),
        keyboardType:
            keyboard ?? (maxLines > 1 ? TextInputType.multiline : null),
        textInputAction: maxLines > 1 ? null : TextInputAction.next,
        maxLines: maxLines,
        errorText: _showErrors ? errors[controller] : null,
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T value,
    required Map<T, String> items,
    required ValueChanged<T?> onChanged,
    String? errorText,
    FocusNode? focusNode,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: DropdownButtonFormField<T>(
        // The default unit changes with the type
        key: ValueKey((label, value)),
        initialValue: value,
        focusNode: focusNode,
        isExpanded: true,
        icon: const Icon(CupertinoIcons.chevron_down, size: 18),
        decoration: InputDecoration(labelText: label, errorText: errorText),
        items: [
          for (final entry in items.entries)
            DropdownMenuItem(value: entry.key, child: Text(entry.value)),
        ],
        onChanged: onChanged,
      ),
    );
  }

  List<Widget> _propertyFields(
    AppLocalizations t,
    Map<TextEditingController, String?> errors,
  ) {
    const number = TextInputType.number;
    const decimal = TextInputType.numberWithOptions(decimal: true);

    return [
      _field(t.infoBedrooms, _bedrooms, errors, keyboard: number),
      _field(t.infoBathrooms, _bathrooms, errors, keyboard: number),
      _field(t.infoFacing, _facing, errors),
      _field(t.fieldSizeM2, _size, errors, keyboard: decimal),
      _field(t.infoFloor, _floor, errors),
      _field(t.infoBedType, _bedType, errors),
      _dropdown<String?>(
        label: t.infoFurnished,
        value: _furnished,
        items: {
          null: t.notSet,
          'FULL': t.furnishedFull,
          'PARTLY': t.furnishedPartly,
          'NONE': t.furnishedNone,
        },
        onChanged: (value) => setState(() => _furnished = value),
      ),
      _field(t.infoBuildingAge, _age, errors, keyboard: number),
      _dropdown<bool?>(
        label: t.infoPets,
        value: _petFriendly,
        items: {null: t.notSet, true: t.answerYes, false: t.answerNo},
        onChanged: (value) => setState(() => _petFriendly = value),
      ),
    ];
  }

  List<Widget> _vehicleFields(
    AppLocalizations t,
    Map<TextEditingController, String?> errors,
  ) {
    return [
      _field(t.fieldMake, _make, errors),
      _field(t.fieldModel, _model, errors),
      _field(t.fieldYear, _year, errors, keyboard: TextInputType.number),
      _field(t.infoSpec, _spec, errors),
    ];
  }

  // A listing in review can't be edited, only its photos are left to send
  Widget _sentBody() {
    final t = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _photos.waiting.isEmpty ? t.listingSent : t.photosNotUploaded,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          BookingPanel(child: ListingPhotoField(controller: _photos)),
          const SizedBox(height: 16),
          AppButton(label: t.done, onPressed: _photos.busy ? null : _leave),
        ],
      ),
    );
  }

  Widget _body(List<ListingCategory> categories) {
    final t = AppLocalizations.of(context);
    final category = _selectedCategory(categories);
    final subcategory = _selectedSubcategory(category);
    final categoryCode = category?.code ?? _category;
    final travel = categoryCode == 'TRAVEL';
    final errors = _errors(t, travel);
    final unit = _priceUnit(subcategory);
    final units = [
      'DAY',
      'NIGHT',
      'MONTH',
      // An old hourly listing keeps its unit
      if (widget.listing?.detail.priceUnit == 'HOUR') 'HOUR',
    ];
    final wrong =
        _showErrors &&
        (errors.values.any((error) => error != null) || unit == null);
    // "Please log in again" is old news once the user is back
    final loggedIn = ref.watch(loggedInProvider);
    var error = _error;
    final needsPlan =
        error is ApiException &&
        (error.code == 'PLAN_REQUIRED' || error.code == 'LISTING_LIMIT');
    if (loggedIn && error is ApiException && error.code == 'UNAUTHORIZED') {
      error = null;
    }

    final moderation = _current?.moderation;
    final reason =
        _status == 'CHANGES_REQUESTED' &&
            moderation?.action == 'REQUEST_CHANGES'
        ? moderation
        : null;
    const decimal = TextInputType.numberWithOptions(decimal: true);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (reason != null) ...[
            BookingPanel(
              child: NoteBanner(
                color: context.colors.warning,
                title: t.moderationReason(
                  showDate(phnomPenhToday(reason.createdAt)),
                ),
                text: reason.reason,
              ),
            ),
            const SizedBox(height: 12),
          ],
          // The category can't change after the listing is made
          if (_isNew) ...[
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [
                for (final item in categories)
                  CategoryCard(
                    category: item,
                    selected: item.code == categoryCode,
                    onTap: () {
                      if (item.code == categoryCode) return;
                      setState(() {
                        _category = item.code;
                        _subcategory = null;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          BookingPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.propertyType, style: boldStyle),
                const SizedBox(height: 8),
                Focus(
                  focusNode: _focusNode('type'),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final item in category?.subcategories ?? const [])
                        SubcategoryChip(
                          label: item.name,
                          selected: item.code == subcategory?.code,
                          onTap: () => setState(() => _subcategory = item.code),
                        ),
                    ],
                  ),
                ),
                if (_showErrors && subcategory == null && _subcategory == null)
                  Text(
                    t.chooseOne,
                    style: TextStyle(color: context.colors.danger),
                  ),
                const SizedBox(height: 16),
                ListingPhotoField(controller: _photos),
                const SizedBox(height: 16),
                Text(t.listingDetails, style: boldStyle),
                const SizedBox(height: 8),
                _field(t.fieldTitle, _title, errors),
                if (travel)
                  ..._vehicleFields(t, errors)
                else
                  ..._propertyFields(t, errors),
                _field(t.fieldPrice, _price, errors, keyboard: decimal),
                _dropdown<String?>(
                  label: t.fieldPriceUnit,
                  value: unit,
                  items: {
                    for (final value in units)
                      value: priceUnitText(t, value) ?? value,
                  },
                  onChanged: (value) => setState(() => _unit = value),
                  errorText: _showErrors && unit == null ? t.chooseOne : null,
                  focusNode: _focusNode('unit'),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _field(
                        t.fieldDiscount,
                        _discount,
                        errors,
                        keyboard: decimal,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: SegmentedButton<String>(
                        showSelectedIcon: false,
                        style: SegmentedButton.styleFrom(
                          selectedBackgroundColor: context.colors.fill,
                          selectedForegroundColor: context.colors.textPrimary,
                          foregroundColor: context.colors.textPrimary,
                        ),
                        segments: const [
                          ButtonSegment(value: 'PERCENT', label: Text('%')),
                          ButtonSegment(value: 'AMOUNT', label: Text(r'$')),
                        ],
                        selected: {_discountType},
                        onSelectionChanged: (value) =>
                            setState(() => _discountType = value.first),
                      ),
                    ),
                  ],
                ),
                _field(
                  t.infoGuests,
                  _maxGuests,
                  errors,
                  keyboard: TextInputType.number,
                ),
                _field(t.fieldDescription, _description, errors, maxLines: 4),
                _field(t.fieldProvince, _province, errors),
                _field(t.fieldArea, _area, errors),
                _field(t.fieldAddress, _address, errors, maxLines: 3),
                const SizedBox(height: 8),
                Text(t.listingContact, style: boldStyle),
                const SizedBox(height: 8),
                _field(t.fieldName, _name, errors),
                _field(
                  t.fieldPhone,
                  _phone,
                  errors,
                  keyboard: TextInputType.phone,
                ),
                _field(t.fieldTelegram, _telegram, errors),
                _field(
                  t.email,
                  _email,
                  errors,
                  keyboard: TextInputType.emailAddress,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (wrong || error != null) ...[
            Text(
              wrong ? t.checkFields : _errorMessage(error!),
              textAlign: TextAlign.center,
              style: TextStyle(color: context.colors.danger),
            ),
            const SizedBox(height: 8),
          ],
          if (needsPlan && !wrong) ...[
            OutlinedButton(
              onPressed: () => context.push('/plans'),
              child: Text(t.seePlans),
            ),
            const SizedBox(height: 8),
          ],
          AppButton(
            label: _isNew ? t.submit : t.save,
            loading: _sending,
            onPressed: _photos.busy ? null : () => _save(category, subcategory),
          ),
          if (_status == 'CHANGES_REQUESTED') ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed:
                  _sending ||
                      _dirty ||
                      _photos.busy ||
                      _photos.waiting.isNotEmpty
                  ? null
                  : _resubmit,
              child: Text(t.resubmit),
            ),
            if (_dirty)
              Text(
                t.saveFirst,
                textAlign: TextAlign.center,
                style: mutedStyle(context),
              ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final categories = ref.watch(categoriesProvider);

    return PopScope(
      canPop: !_sending && !_dirty && !_photos.busy && _photos.waiting.isEmpty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || _sending || _photos.busy) return;
        if (await _confirm(t.discardTitle, t.discard) && mounted) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isNew ? t.addListingTitle : t.editListingTitle),
        ),
        body: SafeArea(
          child: categories.when(
            skipLoadingOnReload: true,
            skipLoadingOnRefresh: !categories.hasError,
            loading: () => const LoadingView(),
            error: (error, stack) => ErrorView(
              error: error,
              onRetry: () => ref.invalidate(categoriesProvider),
            ),
            // Nothing can be typed while a call is running
            data: (items) => AbsorbPointer(
              absorbing: _sending,
              child: _sent ? _sentBody() : _body(items),
            ),
          ),
        ),
      ),
    );
  }
}
