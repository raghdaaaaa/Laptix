# Laptix API

Small REST API behind the Laptix Flutter app. It reuses the app's own
`RecommendationEngine` and `LaptopCheckerService` (same logic, same texts).
No external packages needed.

## Run
```
dart run bin/server.dart          # http://localhost:8080
PORT=3000 dart run bin/server.dart
dart run test/smoke_test.dart     # 13 checks
```

## Endpoints
| Method | Path | Body | Returns |
|---|---|---|---|
| GET | /health | - | `{"status":"ok"}` |
| GET | /majors | - | `{"majors":[...]}` |
| GET | /usages | - | `{"usages":[...]}` |
| GET | /budgets | - | `{"budgets":[{"title","value","badge?"}]}` |
| POST | /recommendations | `{"major","usages":[...],"budget"}` | specs + reasons + `budgetWarning` |
| POST | /checks | `{"cpu","ram","storage","gpu"}` | level, matched usages, statuses, reasons |

`cpu` = Basic / Medium / High. `gpu` = Integrated / Entry-level Dedicated / Dedicated.
`ram` and `storage` are numbers in GB (e.g. 16, 512).

Errors are always JSON: `{"error":"..."}` with 400 (bad input), 404 (no route),
405 (wrong method) or 500.

## Example
```
curl -X POST localhost:8080/recommendations \
  -H 'Content-Type: application/json' \
  -d '{"major":"Computer Science","usages":["Programming","Study"],"budget":"$800 - $1,200"}'
```

## From the Flutter app
- Android emulator: `http://10.0.2.2:8080`
- iOS simulator / desktop / web: `http://localhost:8080`
- Real phone: your PC's local IP, same Wi-Fi.
