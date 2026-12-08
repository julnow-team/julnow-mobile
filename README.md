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

## Team guide

Folders, how to add a feature (copy the categories example), errors, Khmer and English text and tests:
[MOBILE.md](https://github.com/julnow-team/julnow-infra/blob/main/docs/MOBILE.md) in julnow-infra.
Setup: [SETUP.md](https://github.com/julnow-team/julnow-infra/blob/main/docs/SETUP.md) (A6).
