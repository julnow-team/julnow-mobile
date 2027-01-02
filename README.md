# julnow-mobile
JulNow Flutter app (Tenant + Owner)

## Run

Start the backend first (Postgres, listing-service, gateway on 8090), then:

```powershell
flutter pub get
flutter run -d emulator-5554
```

The emulator reaches the gateway at `http://10.0.2.2:8090`. On a real phone, with a cable or on the Wi-Fi, follow
[PHONE.md](https://github.com/julnow-team/julnow-infra/blob/main/docs/PHONE.md) in julnow-infra.

Before a PR: `flutter analyze` and `flutter test`.

## Build an APK

The address of the gateway is put into the APK when it is built. The files are in `build/app/outputs/flutter-apk/`.

```powershell
# phone with a USB cable, also for the demo. Needs: adb reverse tcp:8090 tcp:8090
flutter build apk --debug --dart-define=API_URL=http://127.0.0.1:8090

# phone on the Wi-Fi, with the IP of the laptop that runs the gateway
flutter build apk --release --dart-define=API_URL=http://192.168.1.10:8090
```

Use http on a trusted Wi-Fi only, because the login goes over it unencrypted.

A release build has a network security config that allows http only to the `API_URL` host, and only when it is a
`192.168.x.x` or `10.x.x.x` address. Android applies it to native code and plugins. The app's own requests are sent
by Dart, which does not check it, so it does not replace https.

The release APK is signed with the debug key, which is fine for the demo. A real keystore is kept outside the repo
and its passwords are never committed.

## Team guide

Folders, how to add a feature (copy the categories example), errors, Khmer and English text and tests:
[MOBILE.md](https://github.com/julnow-team/julnow-infra/blob/main/docs/MOBILE.md) in julnow-infra.
Setup: [SETUP.md](https://github.com/julnow-team/julnow-infra/blob/main/docs/SETUP.md) (A6).
