# P2 — Deep Links and State Restoration

## Problem
Pilgrims share WhatsApp shuttle links (e.g. `tdbshuttle://trips?routes=NLK-PMB&date=2026-12-27`), switch routes/dates rapidly over a slow `200–1500 ms` mobile connection, expect the system back button to return to their previous selection, and often have their app killed in the background while checking messages.

## Assumptions
- **Custom URI format**: Accepted both `routes=` (as specified in `tdbshuttle://trips?routes=NLK-PMB&date=2026-12-27`) and `route=`, case-insensitive route codes (`NLK-PMB`, `PMB-NLK`, `CNG-PMB`), and strict ISO `YYYY-MM-DD` dates. Invalid or unknown route/date values fall back gracefully to the persisted/default selection rather than crashing.
- **Deep link precedence**: When opened via a deep link, the deep link's route/date overrides the previously persisted selection, pushes the prior active selection onto the back stack (when warm), and becomes the newly persisted selection.
- **Back-stack scope**: System back steps through in-session route/date selections first; once the selection stack is empty, system back exits the app normally.

## Decisions & Trade-offs
- **Dual Persistence (`SecureLocalStorage` + `restorationScopeId`)**: Persisted `selectedRouteId` and `selectedDateIso` in `SecureLocalStorage` on every selection change alongside `restorationScopeId` on `MaterialApp.router` and `GoRouter`. Relying on `RestorableProperty` alone only survives OS background eviction, whereas `SecureLocalStorage` survives both OS process eviction and explicit user app-close/reopen.
- **Monotonic Request Generation Token (`_activeRequestId`) over Sequential Queueing**: In `TripListBloc`, every route/date/deep-link/back transition increments `_activeRequestId` before `await _getTrips(...)` (and pagination captures `_activeRequestId`). When an older slow response resolves after a newer one, `requestId != _activeRequestId` discards it immediately ("latest-wins") instead of forcing the user to wait in a sequential queue.
- **In-Bloc `selectionHistory` + `PopScope`**: Intercepting system back via `PopScope(canPop: !state.canGoBackSelection)` keeps the single-screen shuttle explorer flicker-free without pushing duplicate `Scaffold` pages onto the navigator stack.

## How to Test
### Automated Commands
```bash
cd /Users/safvan/projects/works/tdb_shuttle_mobile
flutter analyze
flutter test
```

### Testing Deep Links on Android (`adb`) & iOS (`xcrun`)
- **Android Emulator / Device**:
  ```bash
  adb shell am start -W -a android.intent.action.VIEW \
    -d "tdbshuttle://trips?routes=NLK-PMB&date=2026-12-27" \
    com.tdb.tdb_shuttle_mobile
  ```
- **iOS Simulator**:
  ```bash
  xcrun simctl openurl booted "tdbshuttle://trips?routes=NLK-PMB&date=2026-12-27"
  ```

### Manual App Steps
1. Open the app, pick `PMB-NLK` and change the date -> force-close/kill the app and reopen -> verify `PMB-NLK` and the chosen date are restored.
2. Trigger the `adb` or `xcrun` deep link above -> verify `Nilakkal → Pamba` (`NLK-PMB`) on `27 Dec 2026` loads immediately.
3. Press the Android system Back button (or iOS back swipe) -> verify it returns to your previous route/date selection.
4. Rapidly tap across all 3 route chips -> verify only the final tapped route's trips appear once responses finish.

### Test Files
- `test/features/trips/p2_deep_link_restoration_test.dart` — Verifies URI parsing, deep link navigation, close/reopen state restoration, system back-button selection history, and deterministic `Completer` proof that a slow earlier response never overwrites a newer selection.
