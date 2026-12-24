# julnow-mobile
JulNow Flutter app (Tenant + Owner)

## Run

Start the backend first (Postgres, listing-service, gateway on 8090), then:

```powershell
flutter pub get
flutter run -d emulator-5554
```

The emulator reaches the gateway at `http://10.0.2.2:8090`. On a real phone use your laptop IP:
`flutter run --dart-define=API_URL=http://<your-ip>:8090`

Before a PR: `flutter analyze` and `flutter test`.

## Build an APK

Use the Wi-Fi IP of the laptop that runs the gateway. The files are in `build/app/outputs/flutter-apk/`.

```powershell
# debug, for the phone test
flutter build apk --debug --dart-define=API_URL=http://<laptop-ip>:8090

# release, for the demo
flutter build apk --release --dart-define=API_URL=http://<laptop-ip>:8090
```

Use http for the demo on a trusted Wi-Fi only, because the login goes over it unencrypted.

A release build has a network security config that allows http only to the `API_URL` host, and only when it is a
`192.168.x.x` or `10.x.x.x` address. Android applies it to native code and plugins. The app's own requests are sent
by Dart, which does not check it, so it does not replace https.

The release APK is signed with the debug key, which is fine for the demo. A real keystore is kept outside the repo
and its passwords are never committed.

## Team guide

Folders, how to add a feature (copy the categories example), errors, Khmer and English text and tests:
[MOBILE.md](https://github.com/julnow-team/julnow-infra/blob/main/docs/MOBILE.md) in julnow-infra.
Setup: [SETUP.md](https://github.com/julnow-team/julnow-infra/blob/main/docs/SETUP.md) (A6).
