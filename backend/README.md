# Laptix API

A small REST API for the Laptix Flutter app. The backend owns the recommendation and laptop-checking logic and returns JSON responses. It uses Dart and dart:io without external packages.

## Run

From the backend/ directory:

```bash
dart pub get
dart run bin/server.dart
```

The server starts at http://localhost:8080. To use another port, set the PORT environment variable before running the server.

## Endpoints

| Method | Path | Body | Returns |
|---|---|---|---|
| GET | /health | - | API status |
| GET | /majors | - | Available majors |
| GET | /usages | - | Available usages |
| GET | /budgets | - | Available budget options |
| POST | /recommendations | major, usages, budget | Recommended specs and reasons |
| POST | /checks | cpu, ram, storage, gpu | Suitability result and spec statuses |

CPU values are Basic, Medium, or High. GPU values are Integrated, Entry-level Dedicated, or Dedicated. RAM and storage are numbers in GB.

Invalid input returns a JSON error with status 400. Unknown routes return 404, unsupported methods return 405, and unexpected server errors return 500.

## Example

```bash
curl -X POST http://localhost:8080/recommendations \
  -H 'Content-Type: application/json' \
  -d '{"major":"Computer Science","usages":["Programming","Study"],"budget":"$800 - $1,200"}'
```

## Test

From the backend/ directory:

```bash
dart run test/smoke_test.dart
```

## Connect from Flutter

- Android emulator: http://10.0.2.2:8080
- iOS simulator, desktop, and web: http://localhost:8080
- Physical phone: use the computer's local IP address and connect both devices to the same Wi-Fi network.

The Flutter app supports a custom address through the API_BASE_URL compile-time setting.
