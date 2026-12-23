# P1 — Trip List and Booking Form

## Problem
Pilgrims need a clear mobile flow to pick a shuttle route and travel date, inspect that day's paginated departures with departure times and live remaining seat counts, and book seats without ever booking departed/full trips or exceeding available capacity—even over a slow (`200–1500 ms`) and unreliable mobile network.

## Assumptions
- **Same-day departure cutoff**: A trip is considered departed once `departureTime <= now` (evaluated on both client UI and `MockApi` server handler).
- **Phone format**: Standard 10-digit Indian mobile numbers (`6–9` prefix, with regional Malayalam/Arabic-Indic/Hindi numerals normalized automatically).
- **Pagination page size**: Defaulted to `5` trips per page (`page`, `perPage`) with scroll-near-bottom + explicit load-more fallback so pagination works seamlessly on both tall tablets and compact phones.
- **No login gate for P1**: Kept booking open with name, phone, and seat count so P1 stays strictly minimal to the problem statement.

## Decisions & Trade-offs
- **BLoC + Clean Architecture (`TripListBloc` + `BookingCubit`)**: Kept list pagination/filter state in `TripListBloc` and isolated form submission lifecycle in a scoped `BookingCubit` inside the modal bottom sheet. Updating only the booked `Trip` in `TripListBloc` (`TripUpdatedAfterBooking`) avoids an extra 200–1500 ms full-list refetch and preserves scroll/pagination position while keeping `InMemoryStore` authoritative.
- **Dual client + MockApi validation**: Form validates live (`AutovalidateMode.onUserInteraction`) and on submit (`1 <= seats <= trip.remainingSeats`), while `POST /bookings` re-checks departure time and remaining seats in memory to guard against stale UI state.
- **Offset pagination (`page` / `perPage`) over cursor pagination**: Simpler and deterministic for fixed daily shuttle schedules sorted by `departureTime`, with ID deduplication in `TripListBloc` when appending pages.

## How to Test
### Automated Commands
```bash
cd /Users/safvan/projects/works/tdb_shuttle_mobile
flutter analyze
flutter test
```

### Key Test Files
- `test/features/trips/trips_booking_widget_test.dart` — Verifies loading state, disabled `Departed` & `Trip Full` buttons, blocking `11` seats when `10` remain, booking `3` seats updating `10 seats remaining` → `7 seats remaining`, unreliable network error + `Retry`, pagination (`5 of 7` → `7 of 7`), and empty date state.
- `test/api/mock_api_test.dart` — Verifies `200–1500 ms` random latency, deep-copy in-memory persistence, and transient failures.

### Manual Steps in App
1. Run `flutter run` in `/Users/safvan/projects/works/tdb_shuttle_mobile`.
2. Switch routes via the horizontal route cards or tap the top Route/Date pill to pick a date in the instant-select compact calendar.
3. Observe `Departed` and `Trip Full` cards are disabled; scroll down to trigger page 2 pagination.
4. Tap **Book Seats** on the `10 seats remaining` trip, test entering `> 10` seats (blocked live), then book `3` seats with name and 10-digit phone and confirm the card updates to **`7 seats remaining`**.
