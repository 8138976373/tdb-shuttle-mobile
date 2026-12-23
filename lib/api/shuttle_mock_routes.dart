import 'package:intl/intl.dart';
import 'package:tdb_shuttle_mobile/api/mock_api.dart';
import 'package:tdb_shuttle_mobile/api/mock_api_exception.dart';
import 'package:tdb_shuttle_mobile/core/router/deep_link_parser.dart';

/// Seeds in-memory routes & trips and registers shuttle endpoints on `MockApi`.
void registerShuttleMockRoutes(MockApi api, {DateTime Function()? clock}) {
  final nowFn = clock ?? DateTime.now;
  final now = nowFn();
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  final deepLinkSampleDate = DateTime(2026, 12, 27);

  final fmt = DateFormat('yyyy-MM-dd');
  final todayKey = fmt.format(today);
  final tomorrowKey = fmt.format(tomorrow);
  final sampleDateKey = fmt.format(deepLinkSampleDate);

  api.store.seedCollection('routes', <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'NLK-PMB',
      'name': 'Nilakkal → Pamba',
      'origin': 'Nilakkal Base',
      'destination': 'Pamba Triveni',
      'tag': 'NLK-PMB · Base Shuttle',
    },
    <String, dynamic>{
      'id': 'PMB-NLK',
      'name': 'Pamba → Nilakkal',
      'origin': 'Pamba Triveni',
      'destination': 'Nilakkal Base',
      'tag': 'PMB-NLK · Return Shuttle',
    },
    <String, dynamic>{
      'id': 'CNG-PMB',
      'name': 'Chengannur → Pamba',
      'origin': 'Chengannur Station',
      'destination': 'Pamba Triveni',
      'tag': 'CNG-PMB · Rail Express',
    },
  ], clearExisting: true);

  DateTime clampToToday(DateTime candidate, {required bool mustBeFuture}) {
    final endOfToday = DateTime(today.year, today.month, today.day, 23, 55);
    final startOfToday = DateTime(today.year, today.month, today.day, 0, 5);
    if (mustBeFuture && candidate.isAfter(endOfToday)) {
      return endOfToday;
    }
    if (!mustBeFuture && candidate.isBefore(startOfToday)) {
      return startOfToday;
    }
    return candidate;
  }

  final departedTime = clampToToday(
    now.subtract(const Duration(hours: 2)),
    mustBeFuture: false,
  );
  final fullTripTime = clampToToday(
    now.add(const Duration(minutes: 45)),
    mustBeFuture: true,
  );
  final tenSeatTripTime = clampToToday(
    now.add(const Duration(hours: 2)),
    mustBeFuture: true,
  );
  final eveningTripTime = clampToToday(
    now.add(const Duration(hours: 4)),
    mustBeFuture: true,
  );

  final seededTrips = <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'trip_np_departed',
      'routeId': 'NLK-PMB',
      'date': todayKey,
      'coachCode': 'TDB-101',
      'departureTime': departedTime.toIso8601String(),
      'totalSeats': 40,
      'remainingSeats': 6,
    },
    <String, dynamic>{
      'id': 'trip_np_full',
      'routeId': 'NLK-PMB',
      'date': todayKey,
      'coachCode': 'TDB-104',
      'departureTime': fullTripTime.toIso8601String(),
      'totalSeats': 40,
      'remainingSeats': 0,
    },
    <String, dynamic>{
      'id': 'trip_np_10seats',
      'routeId': 'NLK-PMB',
      'date': todayKey,
      'coachCode': 'TDB-108',
      'departureTime': tenSeatTripTime.toIso8601String(),
      'totalSeats': 40,
      'remainingSeats': 10,
    },
    <String, dynamic>{
      'id': 'trip_np_evening',
      'routeId': 'NLK-PMB',
      'date': todayKey,
      'coachCode': 'TDB-112',
      'departureTime': eveningTripTime.toIso8601String(),
      'totalSeats': 40,
      'remainingSeats': 22,
    },
    <String, dynamic>{
      'id': 'trip_np_late_1',
      'routeId': 'NLK-PMB',
      'date': todayKey,
      'coachCode': 'TDB-116',
      'departureTime':
          clampToToday(
            now.add(const Duration(hours: 5)),
            mustBeFuture: true,
          ).toIso8601String(),
      'totalSeats': 40,
      'remainingSeats': 28,
    },
    <String, dynamic>{
      'id': 'trip_np_late_2',
      'routeId': 'NLK-PMB',
      'date': todayKey,
      'coachCode': 'TDB-120',
      'departureTime':
          clampToToday(
            now.add(const Duration(hours: 6)),
            mustBeFuture: true,
          ).toIso8601String(),
      'totalSeats': 40,
      'remainingSeats': 32,
    },
    <String, dynamic>{
      'id': 'trip_np_late_3',
      'routeId': 'NLK-PMB',
      'date': todayKey,
      'coachCode': 'TDB-124',
      'departureTime':
          clampToToday(
            now.add(const Duration(hours: 7)),
            mustBeFuture: true,
          ).toIso8601String(),
      'totalSeats': 40,
      'remainingSeats': 36,
    },
    <String, dynamic>{
      'id': 'trip_pn_1',
      'routeId': 'PMB-NLK',
      'date': todayKey,
      'coachCode': 'TDB-205',
      'departureTime': tenSeatTripTime.toIso8601String(),
      'totalSeats': 40,
      'remainingSeats': 10,
    },
    <String, dynamic>{
      'id': 'trip_cp_1',
      'routeId': 'CNG-PMB',
      'date': todayKey,
      'coachCode': 'TDB-301',
      'departureTime': eveningTripTime.toIso8601String(),
      'totalSeats': 45,
      'remainingSeats': 14,
    },
    <String, dynamic>{
      'id': 'trip_np_tomorrow_1',
      'routeId': 'NLK-PMB',
      'date': tomorrowKey,
      'coachCode': 'TDB-115',
      'departureTime':
          DateTime(
            tomorrow.year,
            tomorrow.month,
            tomorrow.day,
            6,
            30,
          ).toIso8601String(),
      'totalSeats': 40,
      'remainingSeats': 10,
    },
    <String, dynamic>{
      'id': 'trip_np_tomorrow_2',
      'routeId': 'NLK-PMB',
      'date': tomorrowKey,
      'coachCode': 'TDB-119',
      'departureTime':
          DateTime(
            tomorrow.year,
            tomorrow.month,
            tomorrow.day,
            9,
          ).toIso8601String(),
      'totalSeats': 40,
      'remainingSeats': 35,
    },
  ];

  if (sampleDateKey != todayKey && sampleDateKey != tomorrowKey) {
    seededTrips.addAll(<Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'trip_np_dl_1',
        'routeId': 'NLK-PMB',
        'date': sampleDateKey,
        'coachCode': 'TDB-401',
        'departureTime': DateTime(2026, 12, 27, 7, 30).toIso8601String(),
        'totalSeats': 40,
        'remainingSeats': 12,
      },
      <String, dynamic>{
        'id': 'trip_np_dl_2',
        'routeId': 'NLK-PMB',
        'date': sampleDateKey,
        'coachCode': 'TDB-405',
        'departureTime': DateTime(2026, 12, 27, 10).toIso8601String(),
        'totalSeats': 40,
        'remainingSeats': 25,
      },
      <String, dynamic>{
        'id': 'trip_pn_dl_1',
        'routeId': 'PMB-NLK',
        'date': sampleDateKey,
        'coachCode': 'TDB-410',
        'departureTime': DateTime(2026, 12, 27, 11, 15).toIso8601String(),
        'totalSeats': 40,
        'remainingSeats': 18,
      },
    ]);
  }

  api.store.seedCollection('trips', seededTrips, clearExisting: true);

  api
    ..registerRoute(MockHttpMethod.get, '/bookings', (ctx) {
      return ctx.store.list('bookings').map((booking) {
        final trip = ctx.store.findById('trips', booking['tripId'].toString());
        final route =
            trip == null
                ? null
                : ctx.store.findById('routes', trip['routeId'].toString());
        return <String, dynamic>{
          ...booking,
          'routeName': route?['name'] ?? 'Shuttle route',
          'date': trip?['date'],
          'departureTime': trip?['departureTime'],
          'status': booking['status'] ?? 'confirmed',
        };
      }).toList();
    })
    ..registerRoute(MockHttpMethod.patch, '/bookings/:id/cancel', (ctx) {
      final id = ctx.pathParams['id']!;
      final booking = ctx.store.findById('bookings', id);
      if (booking == null) {
        throw MockApiException.notFound(
          message: 'Booking was not found.',
          latencyMs: ctx.latencyMs,
        );
      }
      if (booking['status'] == 'cancelled') {
        return <String, dynamic>{
          'booking': booking,
          'trip': ctx.store.findById('trips', booking['tripId'].toString()),
        };
      }
      final trip = ctx.store.findById('trips', booking['tripId'].toString());
      if (trip == null) {
        throw MockApiException.notFound(
          message: 'Trip was not found.',
          latencyMs: ctx.latencyMs,
        );
      }
      if (!DateTime.parse(trip['departureTime'].toString()).isAfter(nowFn())) {
        throw MockApiException.conflict(
          message:
              'This trip has departed. Its booking can no longer be cancelled.',
          latencyMs: ctx.latencyMs,
        );
      }
      final seats = (booking['seats'] as num).toInt();
      final updatedTrip =
          ctx.store.update('trips', trip['id'].toString(), <String, dynamic>{
            'remainingSeats': (trip['remainingSeats'] as num).toInt() + seats,
          })!;
      final updatedBooking =
          ctx.store.update('bookings', id, const <String, dynamic>{
            'status': 'cancelled',
          })!;
      final route = ctx.store.findById('routes', trip['routeId'].toString());
      return <String, dynamic>{
        'booking': <String, dynamic>{
          ...updatedBooking,
          'routeName': route?['name'] ?? 'Shuttle route',
          'date': trip['date'],
          'departureTime': trip['departureTime'],
        },
        'trip': updatedTrip,
      };
    })
    ..registerRoute(MockHttpMethod.get, '/trips', (ctx) {
      final routeId = DeepLinkParser.normalizeRouteCode(
        ctx.queryParameters['routeId']?.toString(),
      );
      final date = ctx.queryParameters['date']?.toString();
      final page =
          int.tryParse(ctx.queryParameters['page']?.toString() ?? '') ?? 1;
      final perPage =
          int.tryParse(ctx.queryParameters['perPage']?.toString() ?? '') ?? 5;

      var trips = ctx.store.list('trips');
      if (routeId != null && routeId.isNotEmpty) {
        trips = trips.where((t) => t['routeId'] == routeId).toList();
      }
      if (date != null && date.isNotEmpty) {
        trips = trips.where((t) => t['date'] == date).toList();
      }
      trips.sort(
        (a, b) => a['departureTime'].toString().compareTo(
          b['departureTime'].toString(),
        ),
      );

      final total = trips.length;
      final safePage = page < 1 ? 1 : page;
      final safePerPage = perPage < 1 ? 5 : perPage;
      final start = (safePage - 1) * safePerPage;
      final pagedItems =
          start >= total
              ? <Map<String, dynamic>>[]
              : trips.skip(start).take(safePerPage).toList();

      return <String, dynamic>{
        'items': pagedItems,
        'total': total,
        'page': safePage,
        'perPage': safePerPage,
      };
    })
    ..registerRoute(MockHttpMethod.post, '/bookings', (ctx) {
      final body = ctx.body ?? const <String, dynamic>{};
      final tripId = body['tripId']?.toString().trim() ?? '';
      final pilgrimName = body['pilgrimName']?.toString().trim() ?? '';
      final phone = body['phone']?.toString().trim() ?? '';
      final seats = int.tryParse(body['seats']?.toString() ?? '') ?? 0;

      final fieldErrors = <String, List<String>>{};
      if (pilgrimName.length < 2) {
        fieldErrors['pilgrimName'] = <String>[
          'Enter pilgrim name (at least 2 characters).',
        ];
      }
      if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
        fieldErrors['phone'] = <String>[
          'Enter a valid 10-digit mobile number.',
        ];
      }
      if (seats <= 0) {
        fieldErrors['seats'] = <String>['Select at least 1 seat.'];
      }
      if (fieldErrors.isNotEmpty) {
        throw MockApiException.validation(
          fieldErrors: fieldErrors,
          latencyMs: ctx.latencyMs,
        );
      }

      final trip = ctx.store.findById('trips', tripId);
      if (trip == null) {
        throw MockApiException.notFound(
          message: 'Selected trip was not found.',
          latencyMs: ctx.latencyMs,
        );
      }

      final departureTime = DateTime.parse(trip['departureTime'].toString());
      if (!departureTime.isAfter(nowFn())) {
        throw MockApiException.conflict(
          message: 'This trip has already departed and cannot be booked.',
          latencyMs: ctx.latencyMs,
        );
      }

      final remaining = (trip['remainingSeats'] as num).toInt();
      if (remaining <= 0) {
        throw MockApiException.conflict(
          message: 'This trip is full.',
          latencyMs: ctx.latencyMs,
        );
      }
      if (seats > remaining) {
        throw MockApiException.validation(
          message: 'Only $remaining seats remain on this trip.',
          fieldErrors: <String, List<String>>{
            'seats': <String>['Only $remaining seats remaining.'],
          },
          latencyMs: ctx.latencyMs,
        );
      }

      final updatedTrip =
          ctx.store.update('trips', tripId, <String, dynamic>{
            'remainingSeats': remaining - seats,
          })!;

      final booking = ctx.store.insert('bookings', <String, dynamic>{
        'tripId': tripId,
        'pilgrimName': pilgrimName,
        'phone': phone,
        'seats': seats,
        'status': 'confirmed',
      });

      return <String, dynamic>{'booking': booking, 'trip': updatedTrip};
    });
}
