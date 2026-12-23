import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:julnow_mobile/core/network/api_client.dart';
import 'package:julnow_mobile/core/network/api_exception.dart';
import 'package:julnow_mobile/features/owner/data/owner_listing_repository.dart';
import 'package:julnow_mobile/features/owner/presentation/photo_picker_provider.dart';

import '../../helpers/fake_adapter.dart';
import 'listing_form_test.dart';

final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);
final gif = Uint8List.fromList(utf8.encode('GIF89a'));
final huge = Uint8List(10 * 1024 * 1024 + 1)..setAll(0, [0xFF, 0xD8, 0xFF]);

Map<String, dynamic> photo(int id, int sortOrder) => {
  'id': id,
  'url': '/api/listings/photos/$id.jpg',
  'sortOrder': sortOrder,
};

// Keeps the photo ids and answers the three photo calls
class PhotoApi extends FakeApi {
  List<int> ids = [];
  int _next = 100;
  // Code for the next uploads, one per call, null = it works
  final List<({int status, String code})?> uploadErrors = [];
  bool lostAnswer = false; // saved, but the answer never comes

  List<Map<String, dynamic>> get _photos => [
    for (final (index, id) in ids.indexed) photo(id, index),
  ];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (!options.path.contains('/photos')) {
      own = {...own, 'photos': _photos};
      return super.fetch(options, requestStream, cancelFuture);
    }
    calls.add('${options.method} ${options.path}');
    if (options.method == 'POST') {
      final error = uploadErrors.isEmpty ? null : uploadErrors.removeAt(0);
      if (error != null) {
        return _answer(error.status, {'code': error.code});
      }
      ids.add(_next++);
      if (lostAnswer) {
        throw DioException.receiveTimeout(
          timeout: const Duration(seconds: 1),
          requestOptions: options,
        );
      }
      return _answer(201, _photos);
    }
    if (options.method == 'DELETE') {
      ids.remove(int.parse(options.path.split('/').last));
    } else {
      final data = options.data as Map<String, dynamic>;
      ids = (data['photoIds'] as List).cast<int>().toList();
    }
    return _answer(200, _photos);
  }

  ResponseBody _answer(int status, Object body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  int get uploads =>
      calls.where((c) => c.startsWith('POST') && _isPhoto(c)).length;

  bool _isPhoto(String call) => call.endsWith('/photos');
}

// The gallery gives these files
List<Override> gallery(List<Uint8List> files) => [
  photoPickerProvider.overrideWithValue(
    (limit) async => [
      // A real file gives new bytes every time it is read
      for (final bytes in files) XFile.fromData(Uint8List.fromList(bytes)),
    ],
  ),
];

Future<void> open(
  WidgetTester tester,
  PhotoApi api,
  List<Uint8List> files, {
  bool edit = false,
  String language = 'en',
}) async {
  await pumpOwner(tester, api, language: language, overrides: gallery(files));
  final label = language == 'en'
      ? (edit ? 'Edit' : 'Add listing')
      : (edit ? 'កែ' : 'បន្ថែមការបង្ហោះ');
  await tap(tester, button(label));
}

Future<void> fill(WidgetTester tester) async {
  await type(tester, 'Title', 'Room near RUPP');
  await type(tester, 'Price (USD)', '80');
  await type(tester, 'Description', 'Quiet room');
  await type(tester, 'Province', 'Phnom Penh');
}

final addBox = find.text('Add photo');
final deletes = find.byTooltip('Delete photo');

void main() {
  test('only a path gets the Gateway URL in front', () {
    expect(
      photoUrl('/api/listings/photos/a.jpg'),
      '$apiBaseUrl/api/listings/photos/a.jpg',
    );
    expect(photoUrl('https://picsum.photos/1'), 'https://picsum.photos/1');
  });

  group('repository', () {
    OwnerListingRepository repository(FakeAdapter adapter) {
      return OwnerListingRepository(
        Dio(BaseOptions(headers: {'Content-Type': 'application/json'}))
          ..httpClientAdapter = adapter,
      );
    }

    test('sends one file in the part "file"', () async {
      final adapter = FakeAdapter(
        statusCode: 201,
        body: jsonEncode([photo(2, 1), photo(1, 0)]),
      );

      final photos = await repository(adapter).uploadPhoto(31, jpeg);

      final request = adapter.requests.single;
      expect(request.path, '/api/listings/31/photos');
      expect(
        request.headers['content-type'],
        startsWith('multipart/form-data'),
      );
      expect((request.data as FormData).files.single.key, 'file');
      expect(photos.map((p) => p.id), [1, 2]); // by sortOrder
    });

    test('a 413 without a code is a too large photo', () {
      final adapter = FakeAdapter(statusCode: 413, body: '{}');

      expect(
        repository(adapter).uploadPhoto(31, jpeg),
        throwsA(
          isA<ApiException>().having((e) => e.code, 'code', 'PHOTO_TOO_LARGE'),
        ),
      );
    });
  });

  testWidgets('a new listing sends its photos after it is made', (
    tester,
  ) async {
    final api = PhotoApi();
    await open(tester, api, [jpeg, jpeg]);
    await tap(tester, addBox);
    expect(deletes, findsNWidgets(2));
    expect(api.uploads, 0);

    await fill(tester);
    await submit(tester, 'Submit');

    expect(api.calls.where((c) => c.startsWith('POST')), [
      'POST /api/listings',
      'POST /api/listings/31/photos',
      'POST /api/listings/31/photos',
    ]);
    expect(find.text('Add New Listing'), findsNothing);
  });

  testWidgets('a failed upload keeps the form and the other photos', (
    tester,
  ) async {
    final api = PhotoApi()
      ..uploadErrors.addAll([null, (status: 500, code: 'INTERNAL_ERROR')]);
    await open(tester, api, [jpeg, jpeg]);
    await tap(tester, addBox);
    await fill(tester);
    await submit(tester, 'Submit');

    expect(
      find.text(
        'Listing sent, but some photos did not upload. Try them again now.',
      ),
      findsOneWidget,
    );
    expect(deletes, findsNWidgets(2));

    await tap(tester, find.text('Try again'));

    expect(api.ids, [100, 101]);
    expect(api.uploads, 3);
    expect(find.text('Sent. Waiting for review.'), findsWidgets);
    await tap(tester, button('Done'));
    expect(find.text('Add New Listing'), findsNothing);
    // The listing was made once
    expect(api.calls.where((c) => c == 'POST /api/listings'), hasLength(1));
  });

  testWidgets('a saved listing uploads, sets the cover and deletes', (
    tester,
  ) async {
    final api = PhotoApi()..ids = [1];
    await open(tester, api, [jpeg], edit: true);
    await type(tester, 'Title', 'New title');

    await tap(tester, addBox);
    expect(api.ids, [1, 100]);

    await tap(tester, find.byTooltip('Use as cover'));
    expect(api.ids, [100, 1]);

    await tap(tester, deletes.first);
    await tap(tester, find.widgetWithText(TextButton, 'Delete photo'));
    expect(api.ids, [1]);
    expect(deletes, findsOneWidget);
    expect(textOf(tester, 'Title'), 'New title');
  });

  testWidgets('no answer but saved is not sent twice', (tester) async {
    final api = PhotoApi()..lostAnswer = true;
    await open(tester, api, [jpeg], edit: true);

    await tap(tester, addBox);

    expect(deletes, findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(api.uploads, 1);
  });

  testWidgets('wrong type and too large are not sent', (tester) async {
    final api = PhotoApi();
    await open(tester, api, [gif], edit: true);
    await tap(tester, addBox);
    expect(find.text('Use a JPEG or PNG photo.'), findsOneWidget);
    expect(api.uploads, 0);
  });

  testWidgets('too large is not sent', (tester) async {
    final api = PhotoApi();
    await open(tester, api, [huge], edit: true);
    await tap(tester, addBox);
    expect(find.text('Photo is too large. 10 MB at most.'), findsOneWidget);
    expect(api.uploads, 0);
  });

  testWidgets('only 10 photos are taken', (tester) async {
    final api = PhotoApi()..ids = [for (var i = 1; i <= 9; i++) i];
    await open(tester, api, [jpeg, jpeg], edit: true);

    await tap(tester, addBox);

    expect(api.uploads, 1);
    expect(deletes, findsNWidgets(10));
    expect(find.text('At most 10 photos.'), findsOneWidget);
  });

  testWidgets('a gallery that does not open shows a message', (tester) async {
    await pumpOwner(
      tester,
      PhotoApi(),
      overrides: [
        photoPickerProvider.overrideWithValue(
          (limit) async => throw PlatformException(code: 'denied'),
        ),
      ],
    );
    await tap(tester, button('Add listing'));

    await tap(tester, addBox);

    expect(find.text("Can't open your photos."), findsOneWidget);
  });

  testWidgets('the server error is shown in Khmer', (tester) async {
    final api = PhotoApi()
      ..uploadErrors.add((status: 413, code: 'PHOTO_TOO_LARGE'));
    await open(tester, api, [jpeg], edit: true, language: 'km');

    await tap(tester, find.text('បន្ថែមរូបភាព'));

    expect(find.text('រូបធំពេក។ មិនលើស 10 MB។'), findsOneWidget);
  });
}
