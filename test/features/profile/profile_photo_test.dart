import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:julnow_mobile/core/network/api_client.dart';
import 'package:julnow_mobile/core/widgets/app_button.dart';
import 'package:julnow_mobile/features/auth/presentation/auth_widgets.dart';
import 'package:julnow_mobile/features/owner/presentation/account_drawer.dart';
import 'package:julnow_mobile/features/owner/presentation/photo_picker_provider.dart';
import 'package:julnow_mobile/features/profile/presentation/profile_avatar.dart';
import 'package:julnow_mobile/features/profile/presentation/profile_photos.dart';

import 'settings_test.dart';

const avatarPath = '/api/auth/me/avatar';
const coverPath = '/api/auth/me/cover';

// A real 1x1 PNG, so the app can show it
final png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

// Answers the photo calls too
class PhotoApi extends FakeApi {
  (int, String)? photoError;
  DioExceptionType? lostAnswer; // saved, but the answer never comes
  bool dropped = false; // sent, but not saved and no answer
  bool offline = false;
  bool profileFails = false; // GET /api/auth/me only
  Completer<void>? holdProfile; // GET /api/auth/me waits for it
  Completer<void>? holdSave; // the Save button waits for it
  Completer<void>? hold; // the upload waits for it
  final List<String> calls = [];
  RequestOptions? last;
  int _next = 1;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'no network (test)',
      );
    }
    if (options.path == '/api/auth/me') {
      if (profileFails && options.method == 'GET') {
        throw DioException(requestOptions: options);
      }
      await (options.method == 'PUT' ? holdSave : holdProfile)?.future;
    }
    if (options.path != avatarPath && options.path != coverPath) {
      return super.fetch(options, requestStream, cancelFuture);
    }
    calls.add('${options.method} ${options.path.split('/').last}');
    last = options;
    await hold?.future;
    if (dropped) throw DioException(requestOptions: options);

    final error = photoError;
    if (error == null) {
      profile = {
        ...profile,
        '${options.path.split('/').last}Url': options.method == 'PUT'
            ? '/api/auth/photos/${_next++}.jpg'
            : null,
      };
      final lost = lostAnswer;
      if (lost == DioExceptionType.badResponse) {
        return ResponseBody.fromString('', 504);
      }
      if (lost != null) {
        throw DioException(requestOptions: options, type: lost);
      }
    }
    return ResponseBody.fromString(
      jsonEncode(error == null ? profile : {'code': error.$2}),
      error?.$1 ?? 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

List<Override> gallery(List<Uint8List> files) => [
  photoPickerProvider.overrideWithValue(
    (limit) async => [for (final bytes in files) XFile.fromData(bytes)],
  ),
];

Future<void> openEdit(
  WidgetTester tester,
  PhotoApi api, {
  List<Override>? overrides,
  String language = 'en',
}) async {
  await pumpSettings(
    tester,
    api,
    language: language,
    overrides: overrides ?? gallery([png]),
  );
  await tap(
    tester,
    find.text(language == 'en' ? 'Personal information' : 'ព័ត៌មានផ្ទាល់ខ្លួន'),
  );
}

final avatarButton = find.byTooltip('Change profile photo');
final coverButton = find.byTooltip('Change cover photo');

// A picked file that is gone when the app reads it
class GoneFile extends XFile {
  GoneFile() : super('gone.jpg');

  @override
  Future<Uint8List> readAsBytes() => throw const FileSystemException('gone');
}

VoidCallback? onPressed(WidgetTester tester, Finder button) => tester
    .widget<IconButton>(
      find.ancestor(of: button, matching: find.byType(IconButton)),
    )
    .onPressed;

// The links of the round photos on screen
Set<String?> avatars(WidgetTester tester) => tester
    .widgetList<ProfileAvatar>(find.byType(ProfileAvatar))
    .map((a) => a.url)
    .toSet();

// The upload is on its way, pumpAndSettle would wait for the spinner
Future<void> pumpUntilSent(WidgetTester tester, PhotoApi api) async {
  for (var i = 0; i < 20 && api.calls.isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
}

void main() {
  testWidgets('a picked photo is uploaded at once and shows everywhere', (
    tester,
  ) async {
    final api = PhotoApi();
    await openEdit(tester, api);
    await tester.enterText(field('Full name'), 'New name');

    await tap(tester, avatarButton);

    expect(api.calls, ['PUT avatar']);
    expect(find.text('New name'), findsOneWidget);
    expect((api.last!.data as FormData).files.single.key, 'file');
    // The profile is not loaded again
    expect(api.requests.where((r) => r.method == 'GET').length, 1);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(avatars(tester), {'/api/auth/photos/1.jpg'});
    await tap(tester, find.byTooltip('Home'));
    expect(avatars(tester), {'/api/auth/photos/1.jpg'});
    await tap(tester, find.byTooltip('Menu'));
    final inMenu = find.descendant(
      of: find.byType(AccountDrawer),
      matching: find.byType(ProfileAvatar),
    );
    expect(tester.widget<ProfileAvatar>(inMenu).url, '/api/auth/photos/1.jpg');
  });

  testWidgets('the cover is its own photo and shows on Settings', (
    tester,
  ) async {
    final api = PhotoApi();
    await openEdit(tester, api);

    await tap(tester, coverButton);
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(api.calls, ['PUT cover']);
    expect(
      tester
          .widgetList<Ink>(find.byType(Ink))
          .map((ink) => (ink.decoration as BoxDecoration?)?.image?.image),
      contains(NetworkImage('$apiBaseUrl/api/auth/photos/1.jpg')),
    );
  });

  testWidgets('a photo can be changed or removed', (tester) async {
    final api = PhotoApi()..profile['avatarUrl'] = '/api/auth/photos/old.jpg';
    await openEdit(tester, api);

    await tap(tester, avatarButton);
    await tap(tester, find.text('Choose a photo'));
    await tap(tester, avatarButton);
    await tap(tester, find.text('Remove photo'));

    expect(api.calls, ['PUT avatar', 'DELETE avatar']);
    expect(avatars(tester), {null});
    // Nothing to remove any more, the gallery opens
    await tap(tester, avatarButton);
    expect(find.text('Remove photo'), findsNothing);
    expect(api.calls.last, 'PUT avatar');
  });

  testWidgets('nothing is sent when the gallery or the sheet is closed', (
    tester,
  ) async {
    final api = PhotoApi()..profile['coverUrl'] = '/api/auth/photos/old.jpg';
    await openEdit(tester, api, overrides: gallery([]));

    await tap(tester, avatarButton);
    await tap(tester, coverButton);
    expect(find.text('Remove photo'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('Remove photo'), findsNothing);
    expect(api.calls, isEmpty);
  });

  for (final (status, code, text) in [
    (413, 'PHOTO_TOO_LARGE', 'Photo is too large. 10 MB at most.'),
    (400, 'PHOTO_TYPE_INVALID', 'Use a JPEG or PNG photo.'),
    (400, 'VALIDATION_FAILED', "This photo can't be read."),
  ]) {
    testWidgets('$code keeps the old photo and the typed text', (tester) async {
      final api = PhotoApi()
        ..profile['avatarUrl'] = '/api/auth/photos/old.jpg'
        ..photoError = (status, code);
      await openEdit(tester, api);
      await tester.enterText(field('Full name'), 'New name');

      await tap(tester, avatarButton);
      await tap(tester, find.text('Choose a photo'));

      expect(find.text(text), findsOneWidget);
      expect(find.text('New name'), findsOneWidget);
      expect(avatars(tester), {'/api/auth/photos/old.jpg'});
      // The next try clears the error
      api.photoError = null;
      await tap(tester, avatarButton);
      await tap(tester, find.text('Choose a photo'));
      expect(find.text(text), findsNothing);
    });
  }

  testWidgets('the gallery does not open', (tester) async {
    await openEdit(
      tester,
      PhotoApi(),
      overrides: [
        photoPickerProvider.overrideWithValue(
          (limit) async => throw PlatformException(code: 'no_access'),
        ),
      ],
    );

    await tap(tester, coverButton);

    expect(find.text("Can't open your photos."), findsOneWidget);
  });

  testWidgets('the picked file can not be read', (tester) async {
    final api = PhotoApi();
    await openEdit(
      tester,
      api,
      overrides: [
        photoPickerProvider.overrideWithValue((limit) async => [GoneFile()]),
      ],
    );

    await tap(tester, avatarButton);

    expect(find.text("This photo can't be read."), findsOneWidget);
    expect(api.calls, isEmpty);
    expect(onPressed(tester, avatarButton), isNotNull);
  });

  testWidgets('a second tap does not open the gallery again', (tester) async {
    final gallery = Completer<List<XFile>>();
    var opened = 0;
    await openEdit(
      tester,
      PhotoApi(),
      overrides: [
        photoPickerProvider.overrideWithValue((limit) {
          opened++;
          return gallery.future;
        }),
      ],
    );

    await tap(tester, avatarButton);
    await tap(tester, coverButton);
    gallery.complete([]);
    await tester.pumpAndSettle();

    expect(opened, 1);
  });

  for (final lost in [
    DioExceptionType.receiveTimeout,
    DioExceptionType.unknown,
    DioExceptionType.badResponse,
  ]) {
    testWidgets('a lost answer is checked (${lost.name})', (tester) async {
      final api = PhotoApi()..lostAnswer = lost;
      await openEdit(tester, api);

      await tap(tester, avatarButton);
      expect(find.byType(FormError), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(avatars(tester), {'/api/auth/photos/1.jpg'});

      await tap(tester, find.text('Personal information'));
      await tap(tester, avatarButton);
      await tap(tester, find.text('Remove photo'));
      expect(api.calls, ['PUT avatar', 'DELETE avatar']);
      expect(find.byType(FormError), findsNothing);
      expect(avatars(tester), {null});
    });
  }

  testWidgets('no answer and nothing saved shows the network error', (
    tester,
  ) async {
    final api = PhotoApi()..dropped = true;
    await openEdit(tester, api);

    await tap(tester, avatarButton);

    expect(find.textContaining("Can't connect"), findsOneWidget);
    expect(avatars(tester), {null});
  });

  testWidgets('the check fails too: the next try loads the profile first', (
    tester,
  ) async {
    final api = PhotoApi()..lostAnswer = DioExceptionType.unknown;
    await openEdit(tester, api);
    api.profileFails = true;

    // Saved, but the app can't know it
    await tap(tester, avatarButton);
    expect(find.textContaining("Can't connect"), findsOneWidget);

    // Still no profile: nothing is sent
    await tap(tester, avatarButton);
    expect(find.byType(FormError), findsOneWidget);
    expect(api.calls, ['PUT avatar']);

    // The second photo is not saved, the link of the first one is no proof
    api
      ..profileFails = false
      ..lostAnswer = null
      ..dropped = true;
    await tap(tester, avatarButton);
    expect(api.calls, ['PUT avatar', 'PUT avatar']);
    expect(find.textContaining("Can't connect"), findsOneWidget);
    expect(avatars(tester), {'/api/auth/photos/1.jpg'});

    api.dropped = false;
    await tap(tester, avatarButton);
    await tap(tester, find.text('Choose a photo'));
    expect(find.byType(FormError), findsNothing);
  });

  testWidgets('leaving while the profile loads first still sends the photo', (
    tester,
  ) async {
    final api = PhotoApi()..lostAnswer = DioExceptionType.unknown;
    await openEdit(tester, api);
    api.profileFails = true;
    await tap(tester, avatarButton);

    api
      ..profileFails = false
      ..lostAnswer = null
      ..holdProfile = Completer();
    await tester.tap(avatarButton);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ProfilePhotos), findsNothing);
    expect(api.calls, ['PUT avatar']);

    api.holdProfile!.complete();
    await tester.pumpAndSettle();

    expect(api.calls, ['PUT avatar', 'PUT avatar']);
    expect(avatars(tester), {'/api/auth/photos/2.jpg'});
  });

  testWidgets('no network keeps the form', (tester) async {
    final api = PhotoApi();
    await openEdit(tester, api);
    await tester.enterText(field('Full name'), 'New name');
    api.offline = true;

    await tap(tester, avatarButton);

    expect(find.textContaining("Can't connect"), findsOneWidget);
    expect(find.text('New name'), findsOneWidget);
    expect(avatars(tester), {null});
  });

  testWidgets('one thing at a time while a photo uploads', (tester) async {
    final api = PhotoApi()..hold = Completer();
    await openEdit(tester, api);

    await tester.tap(avatarButton);
    await pumpUntilSent(tester, api);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<AppButton>(find.byType(AppButton)).onPressed, isNull);
    await tester.tap(coverButton);
    await tester.pump();
    expect(api.calls, ['PUT avatar']);

    api.hold!.complete();
    await tester.pumpAndSettle();
    expect(
      tester.widget<AppButton>(find.byType(AppButton)).onPressed,
      isNotNull,
    );
  });

  testWidgets('no photo change while Save is sending', (tester) async {
    final api = PhotoApi()..holdSave = Completer();
    await openEdit(tester, api);

    await tester.ensureVisible(find.byType(AppButton));
    await tester.tap(find.byType(AppButton));
    await tester.pump();

    expect(onPressed(tester, avatarButton), isNull);
    expect(onPressed(tester, coverButton), isNull);
    api.holdSave!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('an upload that fails after leaving changes nothing', (
    tester,
  ) async {
    final api = PhotoApi()
      ..profile['avatarUrl'] = '/api/auth/photos/old.jpg'
      ..photoError = (413, 'PHOTO_TOO_LARGE')
      ..hold = Completer();
    await openEdit(tester, api);
    await tap(tester, avatarButton);
    await tester.tap(find.text('Choose a photo'));
    await pumpUntilSent(tester, api);
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    api.hold!.complete();
    await tester.pumpAndSettle();

    expect(api.calls, ['PUT avatar']);
    expect(avatars(tester), {'/api/auth/photos/old.jpg'});
    expect(tester.takeException(), isNull);
  });

  testWidgets('the upload goes on after leaving the screen', (tester) async {
    final api = PhotoApi()..hold = Completer();
    await openEdit(tester, api);
    await tester.tap(avatarButton);
    await pumpUntilSent(tester, api);
    await tester.pageBack();
    await tester.pumpAndSettle();

    api.hold!.complete();
    await tester.pumpAndSettle();

    expect(avatars(tester), {'/api/auth/photos/1.jpg'});
  });

  testWidgets('Khmer texts', (tester) async {
    final api = PhotoApi()..profile['avatarUrl'] = '/api/auth/photos/old.jpg';
    await openEdit(tester, api, language: 'km');

    await tap(tester, find.byTooltip('ប្ដូររូប Profile'));

    expect(find.text('ជ្រើសរូប'), findsOneWidget);
    expect(find.text('ដករូបចេញ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
