# Laptix

**Find the right laptop for your studies, or check whether the one you have is good enough.**

Laptix is a Flutter app that helps students choose laptop specifications based on their major, intended usage, and budget. It also checks whether an existing laptop can handle different study and work tasks.

The app sends recommendation and compatibility requests to a small Dart REST API. The API validates the input and returns the result as JSON.

## Screenshots

<p align="center">
  <img src="docs/screenshots/01-home.png" width="150" alt="Home" />
  <img src="docs/screenshots/02-major.png" width="150" alt="Major" />
  <img src="docs/screenshots/03-usage.png" width="150" alt="Usage" />
  <img src="docs/screenshots/04-budget.png" width="150" alt="Budget" />
  <img src="docs/screenshots/05-result.png" width="150" alt="Result" />
  <img src="docs/screenshots/06-checker.png" width="150" alt="Checker" />
</p>

## Features

**Find My Laptop** asks for the student's major, selected usages, and budget. It returns recommended CPU, RAM, storage, and GPU specifications with explanations. A budget alert appears when the selected budget cannot cover the ideal specifications.

**Laptop Checker** takes a laptop's CPU, RAM, storage, and GPU and returns a suitability level, per-spec status, and lists of supported and unsupported use cases.

## Budget

Budget choices are displayed in Egyptian pounds (EGP), using approximate conversions of the original USD ranges. These are planning ranges, not live laptop prices.

## API

The backend is in the backend/ folder and uses Dart with dart:io. It does not require external packages.

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /health | Check that the API is running |
| GET | /majors | Return available majors |
| GET | /usages | Return available usages |
| GET | /budgets | Return available budget options |
| POST | /recommendations | Generate laptop recommendations |
| POST | /checks | Check laptop compatibility |

The Flutter app currently sends POST requests for recommendations and laptop checks. The questionnaire options remain local in the UI for now.

## Run the backend

Open a terminal in the project folder:

```bash
cd backend
dart run bin/server.dart
```

The API starts at http://localhost:8080.

To run the backend checks, open another terminal in the backend/ folder and run:

```bash
dart run test/smoke_test.dart
```

## Run the Flutter app

Open another terminal in the project root:

```bash
flutter pub get
flutter run
```

The default API address is selected for the platform:

- Android emulator: http://10.0.2.2:8080
- Web, iOS simulator, and desktop: http://localhost:8080

### Run on a physical Android phone over USB

Keep the backend running on the computer, connect the phone with USB debugging enabled, then run:

```bash
adb reverse tcp:8080 tcp:8080
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

ADB reverse forwards the phone's local port 8080 to the computer's port 8080. Run the adb reverse command again after reconnecting or restarting the phone. This setup is for local development only.

You can also connect the phone and computer to the same Wi-Fi network and pass the computer's local IP address through API_BASE_URL.

### Build an installable APK

A release APK must point to a backend URL that is reachable from the phone over the internet. Deploy the backend first and use its HTTPS URL:

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://YOUR_DEPLOYED_API_URL
```

The APK is generated at:

```
build/app/outputs/flutter-apk/app-release.apk
```

Do not use localhost, 127.0.0.1, 10.0.2.2, or a computer's private LAN IP for an APK that should work away from your development setup. The release app requires API_BASE_URL to be provided; local HTTP traffic is enabled only for Android debug and profile builds.

## Run Flutter checks

```bash
flutter analyze
flutter test
```

## Tech

- Flutter and Dart
- Dio for HTTP requests
- Cubit for loading, success, and error states
- Dart REST API using dart:io

## Limitations

- Recommendations use general specification guidelines, not live laptop listings or prices.
- The API does not use a database, authentication, or user accounts.
- Questionnaire options are currently defined in the Flutter UI.
